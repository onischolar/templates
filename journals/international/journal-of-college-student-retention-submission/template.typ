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
  show figure.where(kind:table).or(figure.where(kind:image)):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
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

  let portal()=if named{
    sec("Funding","funding")
    if not has(s("funding")) and g("funding_status",d:"unspecified")=="none"{
      heading(numbering:none)[Funding]
      [This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]
    }
    sec("Declaration of conflicting interests","conflicts")
    if not has(s("conflicts")) and g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Declaration of conflicting interests]
      [The authors declare no conflicting interests.]
    }
  }
  let cover-page()={title-block();if named{ident();sec("Acknowledgments","acknowledgements");sec("Author contributions","author-contributions");sec("Ethical considerations","ethics");sec("Consent to participate","consent-participate");sec("Consent for publication","consent-publication");sec("Data availability","data-availability")}}
  if mode=="title"{cover-page()}
  else if mode=="portal"{title-block(t:[Submission portal declarations]);title-block();portal()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{ident();s("cover-letter")}}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();s("supplement");refs()}
  else{
    let full=mode=="review-copy"
    if full and named{cover-page();pagebreak(weak:true)}else if named{title-block();ident();pagebreak(weak:true)}
    abstract()
    if has(s("body")){
      if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
      title-block()
      oni-run-in-headings(s("body"))
    }else if not named and not has(s("abstract")){title-block()}
    s("tables")
    s("figures")
    if named{
      if not full{sec("Ethical considerations","ethics");sec("Consent to participate","consent-participate");sec("Consent for publication","consent-publication");sec("Data availability","data-availability")}
      if full{portal()}
      else{
        if has(s("acknowledgements")) or has(s("author-contributions")){
          notice("Acknowledgments and author contributions are in the separate cover page. Select “Separate title page” to export them.","致谢和作者贡献在独立封面，请选择“独立题名页”导出。","致謝和作者貢獻在獨立封面，請選擇「獨立題名頁」匯出。")
        }
        if has(s("conflicts")) or has(s("funding")) or g("conflict_status",d:"unspecified")=="none" or g("funding_status",d:"unspecified")=="none"{
          notice("Enter funding and competing interests in the submission form. Select “Portal declarations” to view them.","资助和利益声明须填写投稿系统，请选择“投稿系统声明”查看。","資助和利益聲明須填入投稿系統，請選擇「投稿系統聲明」查看。")
        }
      }
    }else{sec("Ethical considerations","ethics-blind");sec("Data availability","data-availability-blind")}
    sec("AI use statement","ai-declaration")
    refs()
    appendix()
    if has(s("supplement")){
      if full{sec("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.","补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充材料」匯出。")}
    }
    if named and has(s("cover-letter")){
      if full{sec("Cover letter","cover-letter")}else{notice("Select “Cover letter” to export the separate cover letter.","请选择“投稿信”单独导出。","請選擇「投稿信」單獨匯出。")}
    }
  }
}
