#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let m(k)=if named {meta.at(k,default:"")} else {""}
  let report=if meta.at("mode",default:"academic")=="masters" {"硕士学位论文开题报告"} else {"学术学位研究生开题报告"}
  let serif=latin-serif.slice(0,2)+zh-serif
  let sans=latin-sans.slice(0,2)+zh-sans
  let heading-no(..vs)={
    let p=vs.pos()
    if p.len()==1 {[第#p.first()章　]}
    else if p.len()==4 {[（#p.last()）]}
    else {numbering("1.1",..p)}
  }
  set document(title:meta.title,author:names)
  let margin=(left:85.05pt,right:85.05pt,top:85.05pt,bottom:85.05pt)
  set page(paper:"a4",margin:margin,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  set super(typographic:false,size:1em * 7 / 12,baseline:-1em * 4.7 / 12)

  let sized(c,n,font:serif,bold:false)=text(font:font,size:n,top-edge:n,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"},c)
  let one(c)=block(above:0pt,below:0pt,width:100%,c)
  let centered(c,n,font:serif,bold:false)=one(align(center,sized(c,n,font:font,bold:bold)))
  context {
    let w=210pt
    let data(t)=block(width:w,above:0pt,below:0pt,par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false,sized(t,16pt)))
    let rows=(
      ("院     （系）",m("department")),
      ("学        科",m("discipline")),
      ("导        师",m("supervisor")),
      ("研   究   生",names.join("、")),
      ("学       号",m("student_number")),
      ("开题报告日期",m("report_date")),
    )
    let title-block=block(width:357pt,above:0pt,below:0pt,par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false,sized(meta.title,18pt)))
    let th=calc.max(18pt,measure(title-block).height)
    let dims=rows.map(((_,t))=>calc.max(16pt,measure(data(t)).height))
    let expansion=th - 18pt + dims.map(x=>calc.max(0pt,x + 4pt - 51.45pt)).sum()
    v(11.35pt)
    centered([南方科技大学],24pt,font:zh-kai,bold:true)
    v(44.6pt)
    centered(report,24pt,font:sans,bold:true)
    v(39.05pt)
    one(grid(columns:(68pt,1fr),align:left+top,sized([题 目：],18pt,font:sans,bold:true),title-block))
    v(calc.max(12pt,59.9pt - calc.min(31pt,th - 18pt)))
    for (i,((label,value),h0)) in rows.zip(dims).enumerate() {
      block(above:0pt,below:0pt,breakable:false,height:calc.max(51.45pt,h0 + 4pt),pad(left:63.1pt,
        grid(columns:(114pt,w),align:left+top,sized(label,16pt,font:sans,bold:true),
          block(width:w,height:h0 + 2.4pt,above:0pt,below:0pt,stroke:(bottom:.65pt),data(value)))))
    }
    v(calc.max(10pt,106pt - calc.max(0pt,expansion - 31pt)))
    centered([研究生院制],16pt,font:sans,bold:true)
  }

  pagebreak(weak:true)
  let running(c)={
    place(bottom+left,dy:5.2pt,line(length:100%,stroke:.75pt))
    align(bottom+center,sized(c,10.5pt))
  }
  set page(header:running([目　录]),header-ascent:7.25pt)
  set heading(numbering:heading-no)
  v(31.55pt)
  centered([目　录],16pt,font:sans)
  v(20.5pt)
  show outline.entry:set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  outline(title:none,depth:3,indent:12pt)
  pagebreak(weak:true)

  set page(header:context {
    let a=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page())
    if a.len()>0 {
      let h0=a.last()
      running(if h0.numbering==none {h0.body} else {[#numbering(h0.numbering,..counter(heading).at(h0.location()))#h0.body]})
    } else {running([])}
  },header-ascent:7.25pt)
  counter(page).update(1)
  counter(heading).update(0)
  show heading:set block(sticky:true)
  show heading.where(level:1):set text(font:sans,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:24pt,below:18pt)
  show heading.where(level:1):it=>{ it;v(11.2pt,weak:true) }
  show heading.where(level:2):set text(font:sans,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"regular")
  show heading.where(level:2):set block(above:24pt,below:6pt)
  show heading.where(level:3):set text(font:sans,size:13pt,top-edge:13pt,bottom-edge:0pt,weight:"regular")
  show heading.where(level:3):set block(above:12pt,below:6pt)
  show heading.where(level:4):set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"regular")
  show heading.where(level:4):set block(above:0pt,below:0pt)
  show heading.where(level:4):set align(left)
  show heading.where(level:4):it=>pad(left:24pt,it)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show figure.where(kind:image):it=>context {
    if it.placement==none {block(above:6pt,below:12pt,it)}
    else {set place(clearance:12pt);it}
  }
  show figure.where(kind:table):set block(above:12pt,below:6pt,breakable:true)
  show figure.where(kind:table):set table(align:center+horizon,stroke:none,inset:(x:3pt,y:3pt))
  show table: t=>{
    let fs=t.fields()
    let cells=fs.remove("children")
    let spec=fs.at("align",default:auto)
    if spec not in (auto,center+horizon,left+top,right+horizon) {
      fs.insert("align",spec.map(a=>if a==left {left+top} else if a==right {right+horizon} else {center+horizon}))
    } else if spec==auto {fs.insert("align",center+horizon)}
    fs.insert("stroke",none)
    fs.insert("inset",(x:3pt,y:3pt))
    if cells.any(x=>x.func()==table.hline or x.func()==table.footer) {t}
    else {align(center,table(..fs,..cells,table.hline(y:0,stroke:1.5pt),table.hline(y:1,stroke:1pt),table.hline(stroke:1.5pt)))}
  }
  show figure.where(kind:table):f=>{
    show table:t=>{
      let fs=t.fields()
      let cells=fs.remove("children")
      let hd=cells.at(0,default:none)
      if f.caption==none or hd==none or hd.func()!=table.header or cells.any(x=>x.func()==table.footer) {t}
      else {
        let n=hd.children.len()
        let spec=fs.at("align",default:auto)
        if spec not in (auto,center+horizon,left+top,right+horizon) {
          fs.insert("align",spec.map(a=>if a==left {left+top} else if a==right {right+horizon} else {center+horizon}))
        } else if spec==auto {fs.insert("align",center+horizon)}
        fs.insert("stroke",none)
        fs.insert("inset",(x:3pt,y:3pt))
        let token=("sustech-table-end",f.location())
        let continued=table.cell(colspan:n,align:center+top,inset:0pt,context {
          if here().page()>f.location().page() {
            let tag=numbering(f.numbering,..f.caption.counter.at(f.location()))
            block(width:100%,inset:(bottom:5pt),block(above:12pt,below:6pt,align(center,sized([续表 #tag　#f.caption.body],11pt))))
          }
        })
        let next=table.cell(colspan:n,align:right+top,inset:0pt,context {
          let last=query(metadata).find(m=>m.value==token)
          if last!=none and here().page() < last.location().page() {
            block(above:3pt,below:0pt,inset:(top:3pt),align(right,sized([续下页],11pt)))
          }
        })
        [#align(center,table(..fs,
          table.header(continued,table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:1pt)),
          ..cells.slice(1),table.hline(stroke:1.5pt),table.footer(next)))#metadata(token)]
      }
    }
    f
  }
  show table.cell:set text(font:serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(supplement:[式])
  let doc=slots.body
  let part(items,idx)={
    let seq(n)=numbering("1-1",calc.max(1,idx),n)
    show figure.where(kind:image):set figure(supplement:[图],numbering:seq)
    show figure.where(kind:table):set figure(supplement:[表],numbering:seq)
    set math.equation(numbering:n=>[(#seq(n))])
    items.join()
  }
  let pending=()
  let chapter=0
  for x in (if doc.func()==[].func() {doc.children} else {(doc,)}) {
    if x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true) {
      part(pending,chapter)
      pending=()
      chapter+=1
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      v(33.15pt)
      x
    } else {pending.push(x)}
  }
  part(pending,chapter)
  if slots.bib_entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    pagebreak(weak:true)
    v(33.15pt)
    heading(level:1,numbering:none,[参考文献])
    set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
    v(15.55pt)
    {block(inset:(left:24.5pt),{set par(first-line-indent:0pt,hanging-indent:23.6pt,leading:5.5pt,spacing:5.5pt); slots.at("bib_manual", default: none)})}
    for e in slots.bib_entries {
      let b=block(above:0pt,below:3pt,breakable:false,inset:(left:24.5pt),par([#e.label#h(23.6pt - 1em)#e.body]))
      if e.target!=none {[#b#label(e.target)]} else {b}
    }
  }
}
