#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let kai=(..zh-kai,..latin-serif)
  let front=(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none,numbering:none)
  set page(..front)
  set document(author:names,title:meta.title)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:12pt,spacing:12pt)
  let p-title()=align(center,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    text(meta.title,size:16pt,weight:"bold")
  })
  let section-title(body)=align(center,text(body,font:hei,size:14pt,weight:"bold"))
  let section-heading(body,listed:true)={
    show heading: set align(center)
    show heading: set text(font:hei,size:14pt,weight:"bold")
    heading(numbering:none,outlined:listed,body)
  }
  let nb(..n)={
    let x=n.pos()
    let a=x.last()
    if x.len()==1 {numbering("一、",a)}
    else if x.len()==2 {numbering("（一）",a)}
    else if x.len()==3 {numbering("1.",a)}
    else if a<=20 {str.from-unicode(0x245f+a)}
    else {numbering("（1）",a)}
  }
  set heading(numbering:nb)
  show heading: set block(above:12pt,below:12pt)
  show heading.where(level:1): set text(font:hei,size:15pt,weight:"bold")
  show heading.where(level:2): set text(font:kai,size:14pt,weight:"regular")
  show heading.where(level:3): set text(font:song,size:12pt,weight:"bold")
  show heading.where(level:4): set text(font:song,size:12pt,weight:"regular")
  show math.equation.where(block:true): set math.equation(numbering:"(1)",number-align:right+horizon)
  show figure.caption: set text(font:song,size:12pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  set figure.caption(separator:[　　])
  show table.cell: set text(font:song,size:10.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,justify:false)
  show table.cell: set align(center)
  if not meta.is_blind {
    page(..front,{
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      if m("entry_code")!="" {align(left,text([作品编号：#m("entry_code")],font:hei,size:16pt,weight:"bold"))}
      else {align(left,text([作品编号：],font:hei,size:16pt,weight:"bold"))}
      v(92pt)
      align(center,{
        set par(first-line-indent:0pt,leading:23pt,spacing:23pt)
        text([2026 年（第十二届）全国大学生统计建模大赛],size:22pt,weight:"bold")
        parbreak()
        text([参　赛　作　品],size:26pt,weight:"bold")
      })
      v(92pt)
      let labels=("参赛学校：","论文题目：","参赛队员：","指导老师：")
      let data=(m("competition_school"),meta.title,names.map(name=>box(name)).join([　]),m("advisers"))
      grid(columns:(110pt,1fr),inset:(y:9pt),align:(left,center),
        ..labels.zip(data).map(((a,b))=>(text(a,size:18pt,font:zh-fangsong),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),text(b,size:18pt,font:zh-fangsong)))).flatten())
    })
  }
  if slots.at("abstract",default:[]) not in (none,[]) {
    p-title();v(12pt)
    section-title[摘要];v(12pt)
    slots.abstract
    if meta.keywords_list.len()>0 {
      parbreak()
      text([关键词：],font:hei,weight:"bold")
      meta.keywords_list.join("；")
    }
    pagebreak(weak:true)
  }
  if slots.body!=[] {
    context if query(heading.where(outlined:true)).len()>0 {
      {
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
        section-title[目录]
        outline(depth:3,title:none,indent:1.5em)
      }
      pagebreak(weak:true)
    }
    context {
      let figs=query(selector(figure).after(<stats-body-start>).before(<stats-body-end>)).filter(it=>it.caption!=none and it.supplement in ([图],[表]))
      if figs.len()>0 {
        section-title[表格与插图清单];v(12pt)
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
        for group in ([表],[图]) {
          for it in figs.filter(it=>it.supplement==group) {
            let loc=it.location()
            link(loc,[#group #numbering("1",counter(figure.where(kind:it.kind)).at(loc).first()). #it.caption.body])
            parbreak()
          }
        }
        pagebreak(weak:true)
      }
    }
  }
  set page(..front,footer:align(center,context text(counter(page).display("1"),font:latin-serif)))
  counter(page).update(1)
  p-title();v(12pt)
  [#metadata(none) <stats-body-start>]
  slots.body
  [#metadata(none) <stats-body-end>]
  if slots.bibliography not in (none,[]) {
    section-heading[参考文献]
    render-bib(slots.bibliography)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {render-appendix(slots.appendix, bare:{section-heading[附录]})}
  if "acknowledgements" in slots and not meta.is_blind {
    section-heading([致谢],listed:false)
    slots.acknowledgements
  }
}
