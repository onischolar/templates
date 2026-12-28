#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let aff(a) = a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let title = g("title")
  let sect(c,k) = if has(s(k)) {heading(numbering:none,c);s(k)}
  let refs(size:12pt,lead:3pt,gap:3pt,hang:.5in,head:[References]) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,head)
      set text(size:size)
      slots.at("bib_manual",default:none)
      if slots.at("bib_entries",default:()).len()>0 {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:hang,leading:lead,entry-spacing:gap)
      }
    }
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  let part=g("document_part",d:"full")
  let meeting=g("meeting",d:"summer")
  let review=part in ("competitive","poster")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:if review{0pt}else{(amount:.5in,all:true)},leading:15.6pt,spacing:15.6pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong(if review{h.body}else{upper(h.body)}))
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("conference-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<conference-deferred>).any(x=>x.value.origin==f.location()) {
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let mark(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    block(width:100%,above:6pt,below:6pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #numbering(f.numbering,n) about here])))
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement))<conference-deferred>]
  }
  let deferred(k)=context {
    for item in query(<conference-deferred>).map(x=>x.value).filter(x=>x.kind==k) {
      v(12pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#metadata(none)#dest(k,item.n)]
      let caption()={
        if item.title!=none{
          block(width:100%,below:6pt,sticky:k==table,strong([#item.supplement #item.lab. #item.title]))
        }
      }
      if k==table{caption()}
      item.body
      if k==image{v(6pt);caption()}
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:6pt,item.note)}
    }
  }
  if has(title){block(width:100%,below:15.6pt,sticky:true,align(if review{left}else{center},strong(if review{title}else{upper(title)})))}
  if named{
    {
      set par(first-line-indent:0pt,spacing:15.6pt)
      for a in authors{block(width:100%,align(center,[#a.name#if has(aff(a)){[, #aff(a)]}]))}
      if authors.len()>0{
        let a=authors.find(a=>a.at("corresponding",default:false))
        if a==none{a=authors.first()}
        let details=(a.name,g("lead_title"),aff(a)).filter(has).join(", ")
        block([For further information, please contact #details#if has(a.at("email",default:"")){[ (#a.email)]}.])
      }
    }
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if has(g("description")){block([Description: #g("description")])}
  }
  let component(t,k)={if has(s(k)){block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong(t));s(k)}}
  if review{
    if part=="poster" and meeting!="winter"{
      component("Statement of Key Contributions","key-contributions")
      if has(s("abstract")) or has(s("body")){
        block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong[Extended Abstract])
        if has(s("abstract")){s("abstract")}
        if has(s("body")){
          show figure.where(kind:image):mark
          show figure.where(kind:table):mark
          s("body")
        }
      }
    }else{
      component(if meeting=="winter"{"Short Abstract"}else{"Abstract"},"abstract")
      component("Statement of Key Contributions","key-contributions")
      {
        show figure.where(kind:image):mark
        show figure.where(kind:table):mark
        component(if meeting=="winter"{"Long Abstract"}else{"Paper"},"body")
      }
    }
    deferred(table)
    deferred(image)
    refs(size:12pt,lead:15.6pt,gap:24pt,hang:0pt,head:[Selected References])
    if has(s("appendix")) {block(width:100%,above:8pt,text(style:"italic")[Appendix is not included in the review submission. Select Proceedings full paper to export it.])}
  }else if part=="extended"{
    block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong[EXTENDED ABSTRACT]))
    component("Research Question","research-question")
    component("Method and Data","method-and-data")
    component("Summary of Findings","summary-of-findings")
    component("Key Contributions","key-contributions-proceedings")
    if has(s("bibliography")) or has(s("bib_manual")){block(width:100%,[References are available upon request.]);block(width:100%,above:8pt,text(style:"italic")[The reference list is not included in this extended proceedings abstract. Select Proceedings full paper to export it.])}
    if has(s("appendix")) {block(width:100%,above:8pt,text(style:"italic")[Appendix is not included in the extended proceedings abstract. Select Proceedings full paper to export it.])}
    if has(s("body")) or has(s("abstract")) {block(width:100%,above:8pt,text(style:"italic")[The main text and abstract are not printed in this extended proceedings abstract. Use the four extended-abstract fields above, or select Proceedings full paper.])}
    if named and has(s("acknowledgements")) {block(width:100%,above:8pt,text(style:"italic")[Acknowledgments are not included in the extended proceedings abstract. Select Proceedings full paper to export them.])}
  }else{
    if has(s("abstract")){block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong[ABSTRACT]));s("abstract")}
    s("body")
    if named{sect("Acknowledgments","acknowledgements")}
    refs(size:12pt,lead:15.6pt,gap:15.6pt,hang:0pt)
    sect("Appendix","appendix")
  }
  if part=="full" and has(s("key-contributions")) {block(width:100%,oni-export-notice("Statement of key contributions: Select the appropriate competitive or poster submission format to export it.","关键贡献声明：请选相应的竞争论文或海报格式导出。","關鍵貢獻聲明：請選相應的競爭論文或海報格式匯出。"))}

  if part!="extended" and ("research-question","method-and-data","summary-of-findings","key-contributions-proceedings").any(k=>has(s(k))) {block(width:100%,oni-export-notice("Extended abstract sections: Select “Proceedings extended abstract” to export them.","扩展摘要栏目：请选择“录用扩展摘要”导出。","延伸摘要欄目：請選擇「錄用延伸摘要」匯出。"))}

}
