#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6/%E6%96%B0%E9%97%BB%E4%B8%8E%E4%BC%A0%E6%92%AD%E7%A0%94%E7%A9%B6.csl")
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let txt(s,c,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt,centered:false)=block(width:100%,above:above,below:below,breakable:true,if centered {align(center,c)}else{c})
 let optional(k,x)=if has(x) {line([#strong(k)#x])}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set heading(numbering:(..ns)=>{
   let levels=ns.pos()
   let k=levels.last()
   if levels.len()==1 {numbering("一、",k)}
   else if levels.len()==2 {numbering("（一）",k)}
   else if levels.len()==3 {numbering("1.",k)}
   else {numbering("（1）",k)}
 })
 show heading:hd=>context {
   set par(first-line-indent:0pt)
   block(sticky:true,above:10pt,below:6pt,txt(if hd.level==1 {12pt}else{10.5pt},[#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.4em)}#hd.body],f:if hd.level==1 {zh-sans}else if hd.level==2 {zh-kai}else{zh-serif}))
 }
 show footnote.entry:_=>[]
 set footnote.entry(separator:none)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let head=t.children.at(0,default:none)
   if head!=none and head.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-sans,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(15pt,meta.title,f:zh-sans),below:8pt,centered:true)
   if named and authors.len()>0 {
     line(txt(10.5pt,authors.map(a=>a.name).join("，")),below:5pt,centered:true)
   }
   optional("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(14pt,val("title_en"),f:latin-serif,w:"bold"),above:8pt,below:6pt,centered:true)}
     optional("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {optional("Keywords: ",meta.keywords_en_list.join("; "))}
   }
 }
 v(10pt)
 let seq(i)=if i < 10 {numbering("①",i)}else{str(i)}
 {
   show footnote:n=>context {
     let i=query(selector(<nw-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=not other-style and b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<nw-authored-note>#super(link(label("nw-note-"+str(i)),seq(i)))]
   }
   slots.body
   if "appendix" in slots {
    let appendix-content = slots.appendix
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
 }
 if named and has(slots.at("acknowledgements",default:none)){optional("致谢：",slots.acknowledgements)}
 context {
   let records=query(<nw-authored-note>)
   if records.len()>0 {
     block(sticky:true,above:12pt,text(font:zh-kai,size:9pt,weight:"bold")[注释])
     set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
     set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if not other-style and target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),seq(i+1))#h(.5em)#r.value.body]#label("nw-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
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
}
