#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k,d:"") = {let v=meta.at(k,default:d); if v==none {d} else {v}}
  let s(k)=slots.at(k, default:[])
  let blind=m("is_blind",d:false)
  let names=if blind {()} else {m("authors",d:()).map(a=>a.name)}
  let who=names.join(", ")
  let title=m("title")
  let form=m("kind",d:"dissertation")
  let advisor=if blind {""} else {m("chair")}
  let co=if blind {""} else {m("cochair")}
  let degree=m("degree")
  let year=m("year")
  let pitch=if m("spacing")=="one-half" {20.7pt} else {27.6pt}
  let gap=pitch - 12pt
  let left-edge=if m("binding",d:false) {90pt} else {72pt}
  let avail=540pt - left-edge
  let pos=m("folio",d:"bottom-right")
  let flip()=pagebreak(weak:true)
  let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
  let flat(c)={set par(first-line-indent:0pt);c}
  let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
  let sec(c,listed:false)=align(center,heading(level:1,outlined:listed,numbering:none,c))
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:(left:left-edge,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:latin-serif, lang:"en", region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:gap,below:gap,sticky:true)
  show link:set text(fill:black)
  let aw=m("abstract_name",d:who)
  sec([ABSTRACT])
  single([#if not blind and aw!="" {[#upper(aw). ]}#title.#if advisor!="" {[ (Under the Direction of #advisor#if co!="" [ and #co]).]}])
  s("abstract")
  flip()
  if not blind and who!="" and m("copyright_year")!="" {
    v(309.5pt);row([© Copyright #m("copyright_year") by #who]);v(20.7pt);row([All Rights Reserved]);flip()
  }
  let pyramid(t)=context {
    let w=t.split(" ").filter(x=>x!="")
    let tw(x)=measure(box(x)).width
    let all=w.join(" ")
    if tw(all)<=avail {row(all)}
    else {
      let cut(start, limit, left) = {
        let rest = w.slice(start).join(" ")
        let broad = tw(rest)
        if broad <= limit { (rest,) }
        else if left == 1 { none }
        else {
          let result = none
          for j in range(start + 1, w.len()).rev() {
            let head = w.slice(start, j).join(" ")
            let span = tw(head)
            if result == none and span <= limit {
              let tail = cut(j, span, left - 1)
              if tail != none { result = (head,) + tail }
            }
          }
          result
        }
      }
      let lines=cut(0,avail,5)
      if lines!=none {for (j,l) in lines.enumerate(){if j>0{v(1.8pt)}; row(l)}}
      else {row(all)}
    }
  }
  let peers=if blind {()} else {m("committee").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))}
  let staff=if blind {()} else { (if advisor=="" {()} else {((advisor,if co=="" {"Committee Chair"} else {"Committee Co-Chair"}),)}) + (if co=="" {()} else {((co,"Committee Co-Chair"),)}) + peers }
  let faculty(a)=block(above:0pt,below:0pt,breakable:false,single({
    if a!=none {block(height:0pt,above:0pt,below:0pt,pdf.artifact(line(length:100%,stroke:.5pt)));v(13.8pt)
      a.at(0);if a.at(1,default:"")!="" {linebreak();a.at(1)}
    }
  }))
  context {
    let title-height=measure(block(width:avail,pyramid(title))).height
    let g=calc.max(12pt,55.2pt - calc.max(0pt,title-height - 25.8pt)/4-calc.max(0,staff.len() - 4)*6pt)
    pyramid(title);v(g);row([by]);v(1.8pt);row(who)
    v(g)
    row([A #form submitted to the Graduate Faculty of\ North Carolina State University\ in partial fulfillment of the\ requirements for the degree of\ #degree])
    v(calc.max(10pt,g - 12pt));row(m("program"))
    v(calc.max(10pt,g - 12pt));row([Raleigh, North Carolina]); v(15.6pt); row(year)
    if staff.len()>0 {
      v(calc.max(10pt,g - 12pt));row([APPROVED BY:]);v(calc.max(20pt,g+17pt))
      align(center,block(width:402pt,above:0pt,below:0pt,
        grid(columns:(1fr,1fr),column-gutter:30pt,row-gutter:if staff.len()>4 {16pt} else {33pt},align:left+top,..staff.map(faculty))))
    }
  }
  flip()
  let folio(fmt) = context {
    let loc = locate(if fmt == "i" {<nc-first-front>} else {<nc-first-body>})
    let n = numbering(fmt, here().page() - loc.page() + if fmt == "i" {2} else {1})
    if pos=="bottom-center" {align(center,n)} else {align(right,n)}
  }
  let header(fmt)=if pos=="top-right" {folio(fmt)} else {none}
  let footer(fmt)=if pos=="top-right" {none} else {folio(fmt)}
  set page(numbering:"i",header:header("i"),footer:footer("i"),header-ascent:10.4pt,footer-descent:7.6pt)
  counter(page).update(2)
  [#metadata(none) <nc-first-front>]
  let front(t,c,listed:false)={sec(t,listed:listed);c;flip()}
  if not blind and s("dedication")!=[]{front([DEDICATION],s("dedication"))}
  if not blind and s("biography")!=[]{front([BIOGRAPHY],s("biography"))}
  if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  let outline-lines(target,depth:3)={
    show outline.entry:it=>block(width:100%,above:0pt,below:gap,breakable:false,single(it))
    outline(title:none,target:target,depth:depth,indent:36pt)
  }
  front([TABLE OF CONTENTS],outline-lines(heading.where(outlined:true)))
  context {
    let tab=figure.where(kind:table)
    let fig=figure.where(kind:image)
    if query(tab).any(f=>f.outlined){front([LIST OF TABLES],outline-lines(tab,depth:none),listed:true)}
    if query(fig).any(f=>f.outlined){front([LIST OF FIGURES],outline-lines(fig,depth:none),listed:true)}
  }
  if not blind and s("authorship-statement")!=[]{front([AUTHORSHIP STATEMENT],s("authorship-statement"),listed:true)}
  set page(numbering:"1",header:header("1"),footer:footer("1"))
  counter(page).update(1)
  [#metadata(none) <nc-first-body>]
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set figure(gap:8pt)
  set figure.caption(separator:[. ])
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true,above:pitch,below:pitch)
  show figure.where(kind:table): f => context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header { f }
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let table-width=if equal {avail} else {measure(t,width:avail).width}
      let header-cols=if equal {range(n).map(_=>1fr)} else {t.columns}
      let header-cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
        let c=x.fields()
        let b=if x.func()==table.cell {c.at("body",default:[])} else {x}
        grid.cell(colspan:c.at("colspan",default:1),single(b))
      })
      let header-height=measure(grid(columns:header-cols,inset:(x:0.7em,y:0pt),..header-cells),width:table-width).height
      set table(stroke:none)
      show table.cell: cell => context {
        let head=cell.y==0
        let continued=head and here().page()>f.location().page()
        let caption=if continued {
          let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
          block(width:table-width,above:0pt,below:0pt,single([Table #num (continued).]))
        } else {[]}
        let gap=if continued {measure(caption,width:table-width).height+8pt} else {0pt}
        block(width:if equal {table-width * cell.colspan / n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continued {place(top+left,dx:0pt,pdf.artifact(caption))}
            place(top+left,dy:gap,line(length:table-width,stroke:0.9pt))
            place(top+left,dy:gap+header-height+8.4pt,line(length:table-width,stroke:0.5pt))
          }
          if continued {v(gap,weak:false)}
          single(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image):f=>context {
    if f.placement==none {block(above:pitch,below:pitch,f)}
    else {set place(clearance:calc.max(pitch,place.clearance.to-absolute()));f}
  }
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  {
    set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1 {[Chapter #a.first():]}else{numbering("1.1",..a)}})
    counter(heading).update(0)
    show heading.where(level:1):h=>{flip();align(center,upper(h))}
    s("body")
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    flip();sec([REFERENCES],listed:true);flat(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap))
  }
  if s("appendix")!=[] {
    flip();sec([APPENDICES],listed:true)
    flip()
    set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1 {[Appendix #numbering("A",a.first()):]}else{numbering("A.1",..a)}})
    counter(heading).update(0)
    show heading.where(level:1):h=>{flip();align(center,h)}
    let doc=s("appendix")
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    let k=xs.position(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    if k==none{heading([]);xs.join()}
    else if k>0{let pre=xs.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};(anchor+(xs.at(k),)+pre+xs.slice(k+1)).join()}
    else{xs.join()}
  }
}
