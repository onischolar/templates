#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show: oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind",d:false)
  let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
  let author=names.join(", ")
  let title=m("title")
  let degree=m("degree")
  let kind=m("kind",d:"dissertation")
  let year=if m("year")!=""{m("year")}else{m("graduation").split(" ").last(default:"")}
  let members=if blind{()}else{m("committee").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))}
  let passed=not blind and m("approved",d:false)
  let next()=pagebreak(weak:true)
  let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c}
  let noindent(c)={set par(first-line-indent:0pt);c}
  let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
  let start=<utah-major>
  let anchors=<utah-entries>
  let mark()=[#metadata(none) #start]
  let app=state("utah-appendix",false)
  let body-page=<utah-body>
  set document(title:title,author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header:none,footer:none)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  row(upper(title));v(57.6pt);row([by]);v(15.6pt);row(author)
  v(57.6pt)
  row([A #kind submitted to the faculty of\ The University of Utah\ in partial fulfillment of the requirements for the degree of])
  v(57.6pt);row(degree)
  v(57.6pt);row(m("department"));v(15.6pt);row([The University of Utah]);v(15.6pt);row(m("graduation"))
  next()
  if not blind {
    v(11.2pt);row([Copyright © #author #year]);v(15.6pt);row([All Rights Reserved]);next()
  }
  row(text(size:14pt,[The University of Utah Graduate School]))
  v(if kind=="thesis"{66.5pt}else{50.4pt})
  row(text(size:14pt,[STATEMENT OF #upper(kind) APPROVAL]))
  v(51pt)
  pad(x:6pt,one({
    grid(columns:(1fr,1.7fr),align:left+top,[The #kind of],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),author))
    if passed {v(9.3pt);[has been approved by the following supervisory committee members:]}
    v(29pt)
    let sign(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),c)
    let person-row((i,a))=(
      sign(a.first()), if i==0 {[ , Chair]} else {[ , Member]},
      { sign(a.at(1,default:""));block(above:0pt,below:0pt,align(center,text(size:5.8pt,[Date Approved]))) }
    )
    if members.len()>0 {
      pad(left:66pt, grid(columns:(1fr,62pt,101pt),column-gutter:3pt,row-gutter:if members.len()>5{14pt}else{26pt},align:left+top,..members.enumerate().map(person-row).flatten()))
    }
    if not blind and m("chair_unit")!="" {
      v(18pt);[and by #underline(m("chair_unit")), #m("chair_role") of];linebreak();underline(m("department"))
    }
    if not blind and m("dean")!="" {v(12pt);[and by #m("dean"), Dean of The Graduate School.]}
  }))
  next()
  let footnum()=context {
    if query(start).all(z=>z.location().page()!=here().page()) {align(center,counter(page).display("i"))}
  }
  set page(numbering:"i",footer:footnum(),footer-descent:21.4pt)
  counter(page).update(3)
  let h1(t,list:true)={
    mark();v(68.8pt)
    align(center,heading(level:1,numbering:none,outlined:list,t))
    v(28pt)
  }
  let front(t,c,list:true)={h1(t,list:list);c;next()}
  front([ABSTRACT],s("abstract"))
  for k in ("dedication","frontispiece","epigraph") {
    if (not blind or k!="dedication") and s(k)!=[]{mark();v(1fr);align(center,noindent(s(k)));v(1fr);next()}
  }
  let words(c)={
    if c.has("text"){c.text}
    else if c.has("children"){c.children.map(words).join()}
    else if c.has("body"){words(c.body)}
    else if c.func() in (linebreak,parbreak,[ ].func()){ " " }
    else {""}
  }
  let contents(target,level:5,main:false)={
    show outline.entry:i=>context{
      let linkto=i.element.location()
      let tagged=query(anchors)
      let group=if main and i.level==1 {tagged.find(z=>z.location().page()==linkto.page())} else {none}
      if group!=none {
        let first=tagged.find(z=>z.value.group==group.value.group)
        if first.location()==group.location() {
          block(width:100%,above:0pt,below:15.6pt,sticky:true,pdf.artifact(one(group.value.group)))
        }
        block(width:100%,above:15.6pt,below:15.6pt,breakable:false,one(link(linkto,i.indented([], [
          #group.value.short #h(16pt)#upper(group.value.title) #box(width:1fr,repeat[.]) #i.page()
        ]))))
      } else if i.element.func()==figure {
        let f=i.element
        let body=if f.kind==image {
          let z=words(f.caption.body)
          let a=z.match(regex("^(.+?[.!?])(?:[ ]+[A-Z]|$)"))
          if a!=none and a.captures.first(default:none)!=none {a.captures.first()}
          else {f.caption.body}
        } else {f.caption.body}
        let tag=numbering(f.numbering,..f.caption.counter.at(linkto))
        block(width:100%,above:0pt,below:15.6pt,breakable:false,one(link(linkto,i.indented([], [
          #tag. #body #box(width:1fr,repeat[.]) #i.page()
        ]))))
      } else {
        block(width:100%,above:if main and i.level==1{15.6pt}else{0pt},below:if i.level==1{15.6pt}else{1.8pt},breakable:false,one(i))
      }
    }
    outline(title:none,target:target,depth:level,indent:18pt)
  }
  front([TABLE OF CONTENTS],contents(heading.where(outlined:true),main:true),list:false)
  context {
    let f=figure.where(kind:image)
    let t=figure.where(kind:table)
    if query(f).any(i=>i.outlined){front([LIST OF FIGURES],{noindent([Figures]);contents(f,level:none)})}
    if query(t).any(i=>i.outlined){front([LIST OF TABLES],{noindent([Tables]);contents(t,level:none)})}
  }
  if s("symbols")!=[]{front([LIST OF SYMBOLS],s("symbols"))}
  if s("abbreviations")!=[]{front([LIST OF ABBREVIATIONS],s("abbreviations"))}
  if s("preface")!=[]{
    front([PREFACE],{s("preface");if not blind and s("acknowledgements")!=[] {parbreak();s("acknowledgements")}})
  }else if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  set page(numbering:"1",footer:none,header-ascent:24.8pt,header:context{
    if query(start).all(z=>z.location().page()!=here().page()){
      let first=locate(body-page)
      align(right,numbering("1",here().page() - first.page() + 1))
    }
  })
  counter(page).update(1)
  [#metadata(none) #body-page]
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set figure(gap:8pt)
  set figure.caption(separator:[. ])
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true,above:27.6pt,below:27.6pt)
  show figure.where(kind:table): f => context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header { f }
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let table-width=if equal {432pt} else {measure(t,width:432pt).width}
      let header-cols=if equal {range(n).map(_=>1fr)} else {t.columns}
      let header-cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
        let c=x.fields()
        let b=if x.func()==table.cell {c.at("body",default:[])} else {x}
        grid.cell(colspan:c.at("colspan",default:1),one(b))
      })
      let header-height=measure(grid(columns:header-cols,inset:(x:0.7em,y:0pt),..header-cells),width:table-width).height
      set table(stroke:none)
      show table.cell: cell => context {
        let head=cell.y==0
        let continued=head and here().page()>f.location().page()
        let caption=if continued {
          let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
          block(width:table-width,above:0pt,below:0pt,one([Table #num (continued).]))
        } else {[]}
        let gap=if continued {measure(caption,width:table-width).height+8pt} else {0pt}
        block(width:if equal {table-width * cell.colspan / n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continued {place(top+left,dx:0pt,pdf.artifact(caption))}
            place(top+left,dy:gap,line(length:table-width,stroke:0.9pt))
            place(top+left,dy:gap+header-height+8.4pt,line(length:table-width,stroke:0.5pt))
          }
          if continued {v(gap,weak:false)}
          one(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image):f=>context{
    if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
    else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
  }
  show heading.where(level:2):h=>align(center,strong(h))
  show heading.where(level:3):h=>align(center,emph(h))
  show heading.where(level:4):h=>align(center,h)
  show heading.where(level:5):h=>strong(h)
  show heading.where(level:6):h=>emph(h)
  let cap-nodes(c)=if c.has("children"){c.children.map(cap-nodes).flatten()}else{(c,)}
  let is-top(el)=el.func()==heading and (el.fields().at("level",default:auto)==1 or (el.fields().at("level",default:auto)==auto and el.fields().at("depth",default:1)==1))
  let chapter(p, t, short, group: "Chapters",source:none)={
    next();mark();[#metadata((short:short,title:t,group:group)) #anchors];v(68.8pt)
    {
      show heading: set par(leading:43.2pt)
      align(center,rehead(source,[#p #linebreak()#upper(t)]))
    }
    v(28pt)
  }
  let numberhead(c)={
    let count=0
    for el in cap-nodes(c){
      if is-top(el) {count+=1;chapter([CHAPTER #count],el.body,str(count),source:el)}
      else {el}
    }
  }
  numberhead(s("body"))
  if s("appendix")!=[]{
    let seq=cap-nodes(s("appendix"))
    let titled=seq.any(is-top)
    let count=0
    let prefix=()
    for el in seq{
      if is-top(el){
        count+=1
        if count==1 {
          let last=prefix.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(q=>q.first()).last(default:none)
          let anchor=if last!=none and prefix.at(last).func()==(context []).func(){prefix.at(last)}else{none}
          if anchor!=none {let removed=prefix.remove(last);anchor}
        }
        chapter([APPENDIX #numbering("A",count)],el.body,numbering("A",count),group:"Appendices",source:el)
        if count==1{prefix.join()}
      }else if not titled and count==0 and el.func() not in (parbreak,[ ].func()){
        count+=1;chapter([APPENDIX A],[SUPPLEMENTAL MATERIAL],"A",group:"Appendices");el
      }else if titled and count==0{prefix.push(el)}else{el}
    }
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])){
    next();h1([REFERENCES]);noindent(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt))
  }
}
