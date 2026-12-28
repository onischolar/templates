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

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%8E%B0%E4%BB%A3%E6%96%87%E5%AD%A6%E7%A0%94%E7%A9%B6%E4%B8%9B%E5%88%8A/%E4%B8%AD%E5%9B%BD%E7%8E%B0%E4%BB%A3%E6%96%87%E5%AD%A6%E7%A0%94%E7%A9%B6%E4%B8%9B%E5%88%8A.csl")
  let authors=if meta.is_blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[])
  let cn=latin-serif+zh-serif
  let mark(i)=if i<=50{numbering("①",i)}else{box(stroke:.35pt,radius:50%,inset:.7pt,text(size:.65em,str(i)))}
  let ank(i)=label("wy-note-"+str(i))
  let r(c)=c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let targets(c)=if r(c){(c.dest,)}else if c.func()==footnote{targets(c.body)}else if c.has("children"){c.children.map(targets).flatten().dedup()}else if c.has("body"){targets(c.body)}else{()}
  let row(c,sz:10.3pt,pitch:18.5pt,font:cn,weight:"regular",where:center,above:0pt,below:0pt)=if ok(c){
    block(width:100%,sticky:true,above:above,below:below,{
      set text(font:font,size:sz,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - sz,spacing:pitch - sz,justify:false)
      align(where,c)
    })
  }
  set page(paper:"a4",margin:(x:35mm,y:27mm),header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:cn,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:8.2pt,spacing:8.2pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: _=>[]
  set heading(numbering:(..p)=>{let n=p.pos();if n.len()==1{numbering("一、",n.first())}else if n.len()==2{numbering("（一）",n.last())}else if n.len()==3{numbering("1.",n.last())}else{numbering("(1)",n.last())}})
  show heading:set text(font:cn,size:10.3pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:8.2pt)
  show heading.where(level:1):set align(center)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8.2pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:cn,size:8.3pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set align(left)
  show figure.where(kind:image):set block(above:18.5pt,below:18.5pt)
  show figure.where(kind:table):f=>{
    if f.caption!=none{block(width:100%,sticky:true,above:18.5pt,below:f.gap,align(left,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
    v(18.5pt)
  }
  set table(stroke:.45pt,align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:cn,size:8.3pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  row(meta.title,sz:23.5pt,pitch:32pt,weight:"bold",below:9pt)
  if ok(g("subtitle")){row([——#g("subtitle")],sz:13.7pt,pitch:22pt,below:8pt)}
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),sz:13.7pt,pitch:21pt,font:zh-fangsong,below:12pt)}
  if ok(s("abstract")){
    block(width:100%,sticky:true,above:8pt,below:12pt,{
      line(length:100%,stroke:.5pt)
      v(5pt)
      set text(font:cn,size:8.3pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:9.65pt,spacing:9.65pt,justify:true)
      [#strong[摘要]#h(.8em)#s("abstract")]
      v(5pt)
      line(length:100%,stroke:.5pt)
    })
  }
  if not meta.is_blind and (ok(g("funding")) or ok(s("acknowledgements"))){
    block(width:100%,above:4pt,below:8.2pt,{
      set text(size:8.3pt)
      set par(first-line-indent:0pt)
      if ok(g("funding")){[基金项目：#g("funding")]}
      if ok(s("acknowledgements")){par(s("acknowledgements"))}
    })
  }
  let end-c=counter("wy-end")
  {
    show footnote:n=>{
      end-c.step()
      context{
        let i=end-c.get().first()
        [#metadata((i,n.body)) <wy-note>#super(link(ank(i),mark(i)))]
      }
    }
    s("body")
    if ok(s("appendix")){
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
  }
  context{
    let ns=query(<wy-note>)
    if ns.len()>0{
      v(18.5pt)
      set text(font:cn,size:8.3pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:16pt,leading:6.5pt,spacing:6.5pt,justify:true)
      let seen=()
      for n in ns{
        let (i,b)=n.value
        let first=if other-style {()} else {targets(b).filter(t=>t not in seen)}
        seen+=first
        par([#metadata(none)#ank(i)#for t in first{[#metadata(none)#t]}#link(n.location(),mark(i))#h(.35em)#unnest(b)])
      }
    }
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang=meta.at("lang",default:"zh-CN")
    let review-note=if bib-lang in ("zh-TW","zh-HK","zh-Hant"){[手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。]}
      else if bib-lang.starts-with("zh"){[手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。]}
      else{[Manually entered references are shown only in the complete checking copy, not in the note-style submission.]}
    block(width:100%,above:6pt,below:6pt,review-note)
    if meta.at("output_part",default:"complete")=="complete"{slots.at("bib_manual",default:none)}
  }
  if authors.len()>0{
    let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
    if units.len()>0{row([(作者单位：#units.join("；"))],sz:8.3pt,pitch:15pt,where:right,above:10pt)}
    if ok(g("phone")){row([联系电话：#g("phone")],sz:8.3pt,pitch:15pt,where:right)}
    if ok(g("contact_email")){row([电子邮箱：#g("contact_email")],sz:8.3pt,pitch:15pt,where:right)}
  }
}
