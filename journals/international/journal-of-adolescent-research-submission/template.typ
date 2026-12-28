#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
    sec("Trial registration","trial-registration")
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
      notice([#id appears after the references.],[#id 排在参考文献之后。],[#id 排在參考文獻之後。])
    }
  }
  let bare(t,hidden:false)={
    let fields=t.fields()
    let cells=fields.remove("children")
    if "label" in fields{let _=fields.remove("label")}
    pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:table(..fields,..cells),title:none,translated:none,note:none,footnotes:none,raw:true))<q-art-item>])
    if not hidden{pdf.artifact(notice([Uncaptioned table appears after the references.],[无题表格排在参考文献之后。],[無題表格排在參考文獻之後。]))}
  }
  let render-art(k)=context{
    let all=query(<q-art-item>).map(r=>r.value).filter(r=>k==none or r.kind==k)
    for (i,r) in all.enumerate(){
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      let cap()=if not r.raw and r.title!=none{
        block(width:100%,sticky:true,below:4pt,strong([#r.supplement #r.n]))
        block(width:100%,sticky:r.kind==table,below:4pt,emph(r.title))
      }
      cap()
      r.body
      if r.translated!=none{block(width:100%,above:4pt,r.translated)}
      if r.note!=none{block(width:100%,above:4pt,r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let disclosures()={
    sec("Acknowledgments","acknowledgements")
    sec("Author contributions","author-contributions")

    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations", "ethics"), ("Consent to participate", "consent-participate"), ("Consent for publication", "consent-publication"), ("Declaration of conflicting interest", "conflicts"), ("Funding statement", "funding"), ("Data availability", "data-availability"),){
      heading(level:2,numbering:none,label)
      if has(s(k)){s(k)}
      else if k=="conflicts" and g("conflict_status",d:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else if k=="funding" and g("funding_status",d:"unspecified")=="none"{[This research received no specific funding.]}
      else if k=="ethics" and g("ethics_status",d:"unspecified")=="none"{[Ethical approval was not required.]}
      else {[Not applicable]}
      parbreak()
    }
  }
  let body-with-methods(extra) = {
    let material=s("body")
    if not has(extra){oni-run-in-headings(material)}
    else{
      let nodes=if has(material){material.fields().at("children",default:(material,))}else{()}
      let depth(h)=if h.at("level",default:auto)==auto{h.at("depth",default:1)}else{h.level}
      let start=nodes.position(h=>if h.func()==heading{
        let name=lower(number-text(h.body))
        name.starts-with("method") or name.starts-with("material and method") or name.starts-with("materials and method") or name.starts-with("research method") or name.starts-with("research design")
      }else{false})
      if start==none{
        let stop=nodes.position(h=>if h.func()==heading{
          let name=lower(number-text(h.body))
          name.starts-with("result") or name.starts-with("finding") or name.starts-with("discussion") or name.starts-with("conclusion")
        }else{false})
        let split=if stop==none{nodes.len()}else{stop}
        oni-run-in-headings(nodes.slice(0,split).join()+heading(numbering:none)[Methods]+extra+nodes.slice(split).join())
      }else{
        let level=depth(nodes.at(start))
        let stop=range(start+1,nodes.len()).find(j=>nodes.at(j).func()==heading and depth(nodes.at(j))<=level)
        let split=if stop==none{nodes.len()}else{stop}
        oni-run-in-headings(nodes.slice(0,split).join()+extra+nodes.slice(split).join())
      }
    }
  }
  let titlepage()={title-block();if named{ident();disclosures()}}
  let pls()={title-block();sec("Plain language title","plain-language-title");sec("Plain language summary","plain-language-summary")}
  if mode=="title"{titlepage()}
  else if mode=="plain-language"{pls()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{ident()};s("cover-letter")}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();s("supplement");refs()}
  else{
    let full=mode=="review-copy"
    if full and named{titlepage()}else if named{title-block();ident()}
    if has(s("abstract")) or meta.keywords_list.len()>0{if named{pagebreak(weak:true)};abstract()}
    if has(s("body")){pagebreak(weak:true);title-block()}else if not named and not has(s("abstract")){title-block()}
    let pos=if named{if has(s("positionality")){s("positionality")}else{s("positionality-blind")}}else{s("positionality-blind")}
    let eth=if named{if has(s("ethics")){s("ethics")}else{s("ethics-blind")}}else{s("ethics-blind")}
    let extra=if has(pos) or has(eth){
      if has(pos){parbreak();[#strong[Positionality.] #pos];parbreak()}
      if has(eth){parbreak();[#strong[Ethical considerations.] #eth];parbreak()}
    }
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>collect(f)
      show table:t=>bare(t)
      body-with-methods(extra)
      s("tables")
      s("figures")
    }
    let data=if named{if has(s("data-availability")){s("data-availability")}else{s("data-availability-blind")}}else{s("data-availability-blind")}
    if has(data){heading(numbering:none)[Data availability];data}
    sec("AI use statement","ai-declaration")
    if named and not full and ("acknowledgements","author-contributions","consent-participate","consent-publication","conflicts","funding").any(k=>has(s(k))){
      notice("Acknowledgments and author declarations are in the separate title page. Select “Separate title page” to export them.","致谢及作者声明在独立题名页，请选择“独立题名页”导出。","致謝及作者聲明在獨立題名頁，請選擇「獨立題名頁」匯出。")
    }
    if has(s("plain-language-title")) or has(s("plain-language-summary")){
      if full{pls()}else{notice("Enter the plain-language title and summary in the submission portal. Select “Plain-language summary” to view them.","通俗摘要需填入投稿系统，请选择“通俗摘要”查看。","通俗摘要須填入投稿系統，請選擇「通俗摘要」查看。")}
    }
    if has(s("supplement")){if full{sec("Supplementary material","supplement")}else{notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.","补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充資料」匯出。")}}
    if named and has(s("cover-letter")){if full{sec("Cover letter","cover-letter")}else{notice("Select “Cover letter” to export the separate cover letter.","请选择“投稿信”单独导出。","請選擇「投稿信」單獨匯出。")}}
    refs()
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>collect(f)
      show table:t=>bare(t)
      appendix()
    }
    render-art(table)
    render-art(image)

  }
}
