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
  let hide-body=mode=="figures"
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
  show figure.where(kind:table).or(figure.where(kind:image)):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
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
  let affiliations(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
  let ident()=if named and authors.len()>0{
      let units=authors.map(affiliations).flatten().dedup()
      block(authors.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{if a.at("corresponding",default:false){
        field("Corresponding author",a.name)
        field("Address",a.at("address",default:""))
        field("Email",a.at("email",default:""))
      }}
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

  let competing()=if named{
    sec("Declaration of competing interests","conflicts")
    if not has(s("conflicts")) and g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Declaration of competing interests]
      [The authors declare no competing interests.]
    }
  }
  let titlepage()={
    title-block()
    if named{
      ident()
      sec("Acknowledgments","acknowledgements")
      sec("Funding","funding")
      if not has(s("funding")) and g("funding_status",d:"unspecified")=="none"{
        heading(numbering:none)[Funding]
        [This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]
      }
      sec("CRediT authorship contribution statement","author-contributions")
      competing()
      sec("Ethical considerations","ethics")
      sec("Consent to participate","consent-participate")
      sec("Consent for publication","consent-publication")
    }
  }
  let discussion()={
    let material=s("body")
    let cog=s("constraints-on-generality")
    if not has(cog){oni-run-in-headings(material)}
    else{
      let nodes=if has(material){material.fields().at("children",default:(material,))}else{()}
      let depth(h)=if h.at("level",default:auto)==auto{h.at("depth",default:1)}else{h.level}
      let start=nodes.position(h=>h.func()==heading and lower(number-text(h.body)).starts-with("discussion"))
      let extra={[#strong[Constraints on Generality.] #cog];parbreak()}
      if start==none{
        let stop=nodes.position(h=>h.func()==heading and lower(number-text(h.body)).starts-with("conclusion"))
        let split=if stop==none{nodes.len()}else{stop}
        oni-run-in-headings(nodes.slice(0,split).join()+heading(numbering:none)[Discussion]+extra+nodes.slice(split).join())
      }else{
        let level=depth(nodes.at(start))
        let stop=range(start+1,nodes.len()).find(j=>nodes.at(j).func()==heading and depth(nodes.at(j))<=level)
        let split=if stop==none{nodes.len()}else{stop}
        oni-run-in-headings(nodes.slice(0,split).join()+extra+nodes.slice(split).join())
      }
    }
  }
  let save-image(f,hidden:false)=context{
    let p=oni-parts(f)
    if p==none{return if hidden{[]}else{f}}
    let n=numbering(f.numbering,counter(figure.where(kind:image)).at(f.location()).first())
    pdf.artifact([#metadata((n:n,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jadp-art>])
    if not hidden{
      block(width:100%,above:lead,below:lead,sticky:true,[#strong[Figure #n] #if p.title!=none{p.title}])
      if p.note!=none{p.note}
      if p.translated!=none{p.translated}
      notice([Figure #n is supplied as an original image file. The Artwork checking copy preserves the figure.],[图 #n 须提交原图，图件核对稿保留插图。],[圖 #n 須提交原圖，圖件核對稿保留插圖。])
    }
  }
  let capture-images()={
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show quote:_=>[]
      show raw:_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jadp-hidden-note>])}
      show figure.where(kind:image):f=>save-image(f,hidden:true)
      show figure.where(kind:table):_=>[]
      show table:_=>[]
      pdf.artifact({discussion();s("figures");s("tables");appendix()})
    }
  }
  set footnote.entry(separator:none) if hide-body
  show footnote.entry:f=>context{if not query(<jadp-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let artwork()=context{
    for (i,r) in query(<jadp-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      block(width:100%,sticky:true,below:4pt,[#strong[Figure #r.n] #if r.title!=none{r.title}])
      r.body
      if r.translated!=none{r.translated}
      if r.note!=none{r.note}
      if r.footnotes!=none{r.footnotes}
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="conflicts"{title-block(t:[Declaration of competing interests]);competing()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{ident();s("cover-letter")}}
  else if mode=="highlights"{title-block(t:[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{title-block(t:[Graphical abstract]);s("graphical-abstract")}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();s("supplement");refs()}
  else if hide-body{
    title-block(t:[Artwork checking copy])
    capture-images()
    artwork()
    {show figure.where(kind:image).or(figure.where(kind:table)):_=>[];show table:_=>[];s("figures")}
  }else{
    let full=mode=="review-copy"
    if full and named{titlepage();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}
    else{
      title-block()
      if named{ident();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}
    }
    abstract()
    if has(s("body")){if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)};title-block()}
    {
      show figure.where(kind:image):f=>if full{f}else{save-image(f)}
      discussion()
      s("tables")
      s("figures")
    }
    if named{
      sec("Data availability","data-availability")
      if not full and ("acknowledgements","author-contributions","funding","conflicts","ethics","consent-participate","consent-publication").any(k=>has(s(k))){
        notice("Author disclosures and acknowledgments are in the separate title page. Select “Separate title page” to export them.","致谢和作者声明在独立题名页，请选择“独立题名页”导出。","致謝和作者聲明在獨立題名頁，請選擇「獨立題名頁」匯出。")
      }
    }else{sec("Ethical considerations","ethics-blind");sec("Data availability","data-availability-blind")}
    sec("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-declaration")
    refs()
    {
      show figure.where(kind:image):f=>if full{f}else{save-image(f)}
      if has(s("appendix")){pagebreak(weak:true);appendix()}
    }
    if has(s("highlights")){
      if full{sec("Highlights","highlights")}else{notice("Highlights are submitted separately. Select “Highlights” to export them.","研究亮点须另交，请选择“研究亮点”导出。","研究亮點須另交，請選擇「研究亮點」匯出。")}
    }
    if has(s("graphical-abstract")){
      if full{sec("Graphical abstract","graphical-abstract")}else{notice("The graphical abstract is a separate file. Select “Graphical abstract” to view it.","图文摘要须另交，请选择“图文摘要”查看。","圖文摘要須另交，請選擇「圖文摘要」查看。")}
    }
    if has(s("supplement")){
      if full{sec("Supplementary material","supplement")}else{notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.","补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充材料」匯出。")}
    }
    if named and has(s("cover-letter")){
      if full{sec("Cover letter","cover-letter")}else{notice("Select “Cover letter” to export the separate cover letter.","请选择“投稿信”单独导出。","請選擇「投稿信」單獨匯出。")}
    }
  }
}
