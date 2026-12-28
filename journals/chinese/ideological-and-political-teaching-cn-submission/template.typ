#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(v)=v not in (none,"",[],[ ],())
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else if n<=35 and n>=21{str.from-unicode(12860+n)}else if n<=50 and n>=36{str.from-unicode(12941+n)}else{numbering("(1)",n)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:2em,justify:true,leading:5.25pt,spacing:5.25pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1 {numbering("一、",a.last())}
    else if a.len()==2 {numbering("1.",a.last())}
    else if a.len()==3{numbering("（1）",a.last())}
    else{circle(a.last())}
  })
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  // Native footnotes are the source-accurate citation input; the CSL fallback is not a replacement for manually formatted source-specific citations.
  // True page-based numbering applies both to manual notes and generated notes.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and (it.dest in targets) {it.body}else{it}
  set footnote.entry(separator:line(length:34%,stroke:.5pt),gap:3.5pt,clearance:12pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:table):f=>{
    if f.caption!=none{block(width:100%,sticky:true,below:f.gap,align(center,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
  }
  set table(align:left+top,stroke:none,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  block(width:100%,sticky:true,above:0pt,below:10.5pt,
    align(center,plain(text(font:zh-sans,weight:"regular",size:14pt,meta.title))))
  if named and authors.len()>0{
    block(width:100%,sticky:true,above:0pt,below:10.5pt,
      align(center,plain(authors.map(a=>a.name).join("　"))))
  }
  if p(slot("abstract")){
    plain([#strong[摘要：]#slot("abstract")])
    parbreak()
  }
  if meta.keywords_list.len()>0{
    plain([#strong[关键词：]#meta.keywords_list.join("；")])
    parbreak()
  }
  // No English abstract is required by the current manuscript instructions.
  if p(slot("abstract-en")) or p(get("title_en")){
    if p(get("title_en")){plain(text(font:latin-serif,weight:"bold",get("title_en")));parbreak()}
    if p(slot("abstract-en")){plain([#strong[Abstract:] #slot("abstract-en")]);parbreak()}
    if meta.keywords_en_list.len()>0{plain([#strong[Keywords:] #meta.keywords_en_list.join("; ")]);parbreak()}
  }
  slot("body")
  if p(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if named{
    if p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if p(get("funding")){
      block(width:100%,above:8pt,plain([〖本文系#get("funding")#if p(get("project_number")){[（课题编号：#get("project_number")）]}的阶段性研究成果。〗]))
    }
    if authors.len()>0 or p(get("author_profile")){
      block(width:100%,sticky:true,above:8pt,below:3pt,plain(strong[作者简介：]))
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(p).dedup()
        let bio=a.at("biography",default:"")
        let email=a.at("email",default:"")
        let items=(a.name,..units,bio,email).filter(p)
        plain(items.join("，"));parbreak()
      }
      if p(get("author_profile")){plain(get("author_profile"))}
    }
  }
}
