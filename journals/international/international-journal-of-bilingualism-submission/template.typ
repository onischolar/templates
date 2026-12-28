#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let lead=15.6pt
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:21.6pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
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
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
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
    if has(g("word_count")){field("Word count",g("word_count"))}
  }
  let notice(en,zh,tw)={
    let lng=meta.at("lang",default:"en-US")
    block(width:100%,above:lead,below:lead,text(style:"italic",if lng in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  }
  let disclosures()={
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")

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
  let abstract()={
    if has(s("abstract")) or (("Aims and Objectives/Purpose/Research Questions", "abstract-aims"), ("Design/Methodology/Approach", "abstract-design"), ("Data and Analysis", "abstract-data-analysis"), ("Findings/Conclusions", "abstract-findings"), ("Originality", "abstract-originality"), ("Significance/Implications", "abstract-significance"), ("Limitations", "abstract-limitations"),).any(row=>has(s(row.last()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in (("Aims and Objectives/Purpose/Research Questions", "abstract-aims"), ("Design/Methodology/Approach", "abstract-design"), ("Data and Analysis", "abstract-data-analysis"), ("Findings/Conclusions", "abstract-findings"), ("Originality", "abstract-originality"), ("Significance/Implications", "abstract-significance"), ("Limitations", "abstract-limitations"),){
        if has(s(k)){block(width:100%,below:lead,[#strong(label+":") #s(k)])}
      }
    }
    section("Trial registration","trial-registration")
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
    doc
  }
  let titlepage()={
    title-block()
    if named{ident();disclosures()}
    section("AI use statement","ai-declaration")
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{
    title-block(t:[Cover letter]);title-block();if named{ident()};s("cover-letter")
  }
  else if mode=="supplement"{
    title-block(t:[Supplementary material]);title-block();s("supplement");refs()
  }
  else{
    if mode=="review-copy" and named{
      titlepage()
      if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
    }
    title-block()
    if mode!="review-copy" and named{ident()}
    abstract()
    s("body")
    s("tables")
    s("figures")
    if named and mode!="review-copy" and (("acknowledgements", "author-contributions", "ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability",)).any(k=>has(s(k))){
      notice("Acknowledgments and author declarations are in the separate title page. Select “Separate title page” to export them.","致谢和作者声明在独立题名页，请选择“独立题名页”导出。","致謝和作者聲明在獨立題名頁，請選擇「獨立題名頁」匯出。")
    }
    if mode!="review-copy" or not named{section("AI use statement","ai-declaration")}
    if not named{
      section("Ethical considerations","ethics-blind")
      section("Consent to participate","consent-participate-blind")
      section("Consent for publication","consent-publication-blind")
      section("Data availability","data-availability-blind")
    }
    refs()
    appendix()
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.","补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充材料」匯出。")}
    }
    if has(s("cover-letter")) and named{
      if mode=="review-copy"{pagebreak(weak:true);section("Cover letter","cover-letter")}
      else{notice("The cover letter is a separate file. Select “Cover letter” to export it.","投稿信是独立文件，请选择“投稿信”导出。","投稿信為獨立檔案，請選擇「投稿信」匯出。")}
    }
  }
}
