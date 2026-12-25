#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body-real=seq(slots.body).any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let mode=g("attachment")
  let working=mode=="working"
  let research=mode in ("","statement","working")
  let impact=mode in ("impact","working")
  let refs=mode in ("references","working")
  let english=not meta.lang.starts-with("zh")
  let lang=if english{"en"}else{"zh"}
  let heading-text(en,zh)=if english{en}else{zh}
  let bib-entries=slots.at("bib_entries",default:())
  let cite-targets=bib-entries.map(e=>label(e.target))
  set document(title:meta.title)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  // Citations in a separately uploaded statement cannot link to a different file.
  // Preserve the visible citation; normal internal cross-references remain links.
  show link:l=>if not refs and l.dest in cite-targets{l.body}else{l}
  let head(t)=heading(t,numbering:none,outlined:false)
  let statement()={
    head(heading-text([Research Project Statement],[研究計劃正文]))
    if not body-real and meta.title!=""{meta.title;parbreak()}
    if has("body"){slots.body}
    if has("timetable"){
      parbreak()
      head(heading-text([Project timetable / Gantt chart],[計劃時間表／甘特圖]))
      s("timetable")
    }
    if has("figures"){
      pagebreak(weak:true)
      parbreak()
      s("figures")
    }
  }
  if working{
    if meta.title!=""{head(meta.title)}
    if not meta.is_blind and meta.authors.len()>0{
      meta.authors.map(a=>a.name).join(", ")
      parbreak()
    }
    if has("abstract"){head(heading-text([Project Abstract],[計劃摘要]));s("abstract")}
  }
  if research{statement()}
  if impact{
    if working{pagebreak(weak:true)}
    head(heading-text([Pathways to Impact Statement],[影響路徑說明]))
    if has("impact"){s("impact")}else if not working{slots.body}
  }
  if refs{
    if working{pagebreak(weak:true)}
    head(heading-text([References],[參考文獻]))
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:2pt,entry-spacing:4pt)}
  }
}
