#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let shown=not meta.is_blind
 let authors=if shown {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let f(k)=get(meta,k)
 let s(k)=get(slots,k)
 let has(x)=x!=none and x!="" and x!=[]
 let cent(x,z,face:zh-serif,bold:false,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,align(center,text(font:face,weight:if bold {"bold"}else{"regular"},size:z,top-edge:z,bottom-edge:0pt,x)))
 let info(k,x)=if has(x) {
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  par([#if has(k){strong(k);h(.3em)}#x])
 }
 let front(k,x,en:false)=if has(x){
  set text(font:if en {latin-serif}else{zh-serif},size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  par([#strong(k)#h(.4em)#x])
 }
 let units(a)=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(has).dedup()
 let mail(a)=get(a,"email")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:27mm,right:27mm),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.4pt),clearance:7pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let targets=slots.bib_entries.map(e=>e.target).filter(has).map(label)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 set heading(numbering:(..marks)=>{
  let n=marks.pos()
  let k=n.last()
  if n.len()==1 {numbering("一、",k)}
  else if n.len()==2 {numbering("（一）",k)}
  else if n.len()==3 {numbering("1.",k)}
  else {numbering("（1）",k)}
 })
 show heading:i=>context {
  set par(first-line-indent:0pt,justify:false)
  block(sticky:true,above:if i.level==1 {9pt}else{6pt},below:6pt,{
   if i.numbering!=none {counter(heading).display(i.numbering);h(.3em)}
   text(font:zh-serif,weight:if i.level<=2 {"bold"}else{"regular"},i.body)
  })
 }
 show quote:set text(font:zh-kai)
 show quote.where(block:true):q=>{
  set text(font:zh-kai)
  set par(first-line-indent:(amount:20pt,all:true))
  pad(left:20pt,par(q.body))
 }
 show raw:set text(font:mono-stack,size:.88em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(align:center,stroke:.45pt,inset:(x:4pt,y:3pt))
 show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.45em))
 show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 {
  set par(first-line-indent:0pt)
  cent(meta.title,18pt,bold:true,below:10pt)
  if shown and authors.len()>0 {
   cent(authors.map(a=>a.name).join("　"),12pt,below:6pt)
   for a in authors {
    let m=mail(a)
    let aa=units(a)
    if aa.len()>0 or has(m) {
     info([作者信息：],([#a.name],aa.join("；"),m).filter(has).join("　"))
    }
   }
   info([作者简介：],f("author_details"))
   info([通讯信息：],f("author_contact"))
   info([基金项目：],f("fund"))
  }
  front([提要：],s("abstract"))
  if meta.keywords_list.len()>0 {front([关键词：],meta.keywords_list.join("；"))}
 }
 v(9pt)
 slots.body
 if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 if shown and has(s("acknowledgements")) {info([致谢：],s("acknowledgements"))}
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
 context {
  let akw=meta.keywords_en_list.len()>0
  let tail={
   if has(f("title_en")) {cent(f("title_en"),14pt,face:latin-serif,bold:true,above:12pt,below:8pt,sticky:has(s("abstract-en")) or akw)}
   if has(s("abstract-en")) {block(width:100%,sticky:akw,breakable:true,front([Abstract:],s("abstract-en"),en:true))}
   if akw {front([Keywords:],meta.keywords_en_list.join("; "),en:true)}
  }
  if has(f("title_en")) or has(s("abstract-en")) or akw {
   let h=measure(block(width:156mm,tail)).height
   block(width:100%,breakable:h>220mm,tail)
  }
 }
}
