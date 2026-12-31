#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.title!=none{
      block(width:100%,sticky:true,below:5pt,strong(p.number))
      block(width:100%,sticky:true,below:5pt,emph(p.title))
    }
    if p.translated!=none{block(width:100%,sticky:true,below:5pt,p.translated)}
    p.body
    if p.note!=none{block(width:100%,above:5pt,p.note)}
    p.footnotes
  })
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let lead=15.6pt
  let hide-body=mode in ("figures","figure-legends")
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set figure(gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true):oni-raw-block
  set math.equation(numbering:"(1)")
  let field(k,v)=if has(v){block(width:100%,[#strong(k+":") #v])}
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);oni-run-in-headings(s(k));parbreak()}
  let title-block(t:title)=if has(t){
    block(width:100%,below:lead,sticky:true,align(center,strong(t)))
  }
  let ident()=if authors.len()>0{
    set par(first-line-indent:0pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(width:100%,units.join("; "))}
      if a.at("corresponding",default:false){block[Corresponding author]}
      for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){field(label,v)}
    }

  }
  let notice(en,zh,tw)={
    let lng=meta.at("lang",default:"en-US")
    block(width:100%,above:lead,below:lead,text(style:"italic",if lng in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      block(width:100%,{set par(first-line-indent:0pt);s("abstract")})
      parbreak()
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:lead,below:lead,[#emph[Keywords:] #meta.keywords_list.join(", ")])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body!=[Appendix]{[. #h.body]}])}
    }
    let nfmt(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:nfmt)
    set math.equation(numbering:n=>[(#nfmt(n))])
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){heading[Appendix]}
    oni-run-in-headings(doc)
  }
  let collect(f,k:none,hidden:false)=context{
    let p=oni-parts(f)
    if p==none{return if hidden{[]}else{f}}
    if k!=none and f.kind!=k{return []}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let number=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,raw:false))<q-art-item>])
    if not hidden{
      let id=[#f.supplement #number]
      if f.kind==image{notice([#id is submitted separately. Select “Figure legends” to view its caption.],[#id 须另交原图，请选择“图题与图注”查看图题。],[#id 須另交原圖，請選擇「圖題與圖註」查看圖題。])}
      else{notice([#id appears after the references.],[#id 排在参考文献之后。],[#id 排在參考文獻之後。])}
    }
  }
  let bare(t,hidden:false)={
    let fields=t.fields()
    let cells=fields.remove("children")
    if "label" in fields{let _=fields.remove("label")}
    pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:table(..fields,..cells),title:none,translated:none,note:none,footnotes:none,raw:true))<q-art-item>])
    if not hidden{pdf.artifact(notice([Uncaptioned table appears after the references.],[无题表格排在参考文献之后。],[無題表格排在參考文獻之後。]))}
  }
  let capture(k)={
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show quote:_=>[]
      show raw:_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<q-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>collect(f,k:k,hidden:true)
      show table:t=>if k==none or k==table{bare(t,hidden:true)}else{[]}
      pdf.artifact({s("body");s("tables");s("figures");appendix()})
    }
  }
  show footnote.entry:f=>context{if not query(<q-hidden-note>).any(m=>m.value==f.note.location()){f}}
  set footnote.entry(separator:none) if hide-body
  let render-art(k,legends:false,no-caption:false)=context{
    let all=query(<q-art-item>).map(r=>r.value).filter(r=>k==none or r.kind==k)
    for (i,r) in all.enumerate(){
      if not legends and (not hide-body or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      let cap()=if not r.raw and r.title!=none{
        block(width:100%,sticky:true,below:4pt,strong([#r.supplement #r.n]))
        block(width:100%,sticky:r.kind==table,below:4pt,emph(r.title))
      }
      if legends{cap();if r.note!=none{r.note};parbreak()}
      else{
        if not no-caption{cap()}
        r.body
        if r.translated!=none and not no-caption{block(width:100%,above:4pt,r.translated)}
        if r.note!=none and not no-caption{block(width:100%,above:4pt,r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let author-material(header:true)=if named{
    if header{title-block();ident()}
    sec("Author biographies","biography")
    sec("Author note","author-note")
    sec("Acknowledgments","acknowledgements")
    sec("Funding","funding")
    sec("Competing interests","conflicts")
    sec("Open science statement","open-science")
    sec("Data availability","data-availability")
    sec("Author contributions","author-contributions")
  }
  let portal(header:true)={
    if header{title-block()}
    abstract()
    sec("Plain language summary title","plain-language-title")
    sec("Plain language summary","plain-language-summary")
  }
  if mode=="author-information"{author-material()}
  else if mode=="portal-text"{portal()}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();s("supplement");refs()}
  else if hide-body{
    title-block(t:if mode=="figures"{[Figure checking copy]}else{[Figure legends]})
    capture(image)
    render-art(image,legends:mode=="figure-legends",no-caption:mode=="figures")
    {
      show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
      show table:_=>[]
      s("figures")
    }
  }
  else{
    let full=mode=="review-copy"
    title-block()
    if named{ident()}
    if full{portal(header:false)} else if has(s("abstract")) or meta.keywords_list.len()>0 or has(s("plain-language-summary")) or has(s("plain-language-title")){
      notice("Enter the abstract, keywords and plain language summary in the submission portal. Select “Portal text” to view them.","摘要、关键词和通俗摘要需填入投稿系统，请选择“投稿系统文本”查看。","摘要、關鍵詞和通俗摘要須填入投稿系統，請選擇「投稿系統文字」查看。")
    }
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if not full{collect(f)}else{f}
      show table:t=>if not full{bare(t)}else{t}
      oni-run-in-headings(s("body"))
      s("tables")
      s("figures")
    }
    if named{sec("Ethical approval and consent","ethics")}else{sec("Ethical approval and consent","ethics-blind")}
    sec("AI use statement","ai-declaration")
    if full and named{author-material(header:false)}
    else if named and ("biography","author-note","acknowledgements","funding","conflicts","open-science","data-availability","author-contributions").any(k=>has(s(k))){
      notice("Enter author biographies, notes and disclosures in the submission portal. Select “Author information” to view them.","作者简介、附注及声明需填入投稿系统，请选择“作者信息”查看。","作者簡介、附註及聲明須填入投稿系統，請選擇「作者資訊」查看。")
    }
    refs()
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if not full{collect(f)}else{f}
      show table:t=>if not full{bare(t)}else{t}
      appendix()
    }
    if not full{render-art(table)}
    if has(s("supplement")){
      if full{sec("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately.","补充材料须另交。","補充資料須另交。")}
    }
  }
}
