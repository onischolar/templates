#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 show:oni-academic-defaults
 let m(k,d:"")={let r=meta.at(k,default:d);if r==none{d}else{r}}
 let s(k)={let r=slots.at(k,default:[]);if r==none{[]}else{r}}
 let blind=m("is_blind",d:false)
 let authors=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let who=if authors.len()>0{authors.join(", ")}else{""}
 let kind=m("kind",d:"dissertation")
 let form=("thesis":"Thesis","dissertation":"Dissertation","treatise":"Treatise").at(kind,default:"Dissertation")
 let degree=m("degree")
 let year=m("defense_year")
 let base=if m("line_spacing")=="one-half"{8.7pt}else{15.6pt}
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
 let flip()=pagebreak(weak:true)
 let ol=m("contents",d:"main")
 let toc-depth=if ol=="main"{1}else{3}
 let folio(n)=context align(center,box(counter(page).display(n)))
 let lines(x)=x.split("\n").map(str.trim).filter(y=>y!="")
 let big(t,listed:true,source:none)=align(center,keep-label(source,heading(level:1,numbering:none,outlined:listed,t)))
 let front(t,c,listed:true)={big(t,listed:listed);c;flip()}
 set document(title:m("title"),author:authors)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:base,spacing:base,justify:false)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1):set text(size:14pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:base,below:base,sticky:true)
 row(text(size:14pt,weight:"bold",[FLORIDA STATE UNIVERSITY]))
 if m("college")!="" {v(26.2pt);row(text(size:14pt,weight:"bold",upper(m("college"))))}
 v(1.1fr)
 block(width:100%,above:0pt,below:0pt,align(center,{
  set par(first-line-indent:0pt,leading:18.2pt)
  text(size:14pt,weight:"bold",upper(m("title")))
 }))
 v(1.15fr)
 row([By]);if who!=""{v(15.6pt);row(text(size:14pt,weight:"bold",upper(who)))}
 v(.8fr)
 row([A #form submitted to the\ #m("department")\ in partial fulfillment of the\ requirements for the degree of\ #degree])
 v(.7fr)
 if year!=""{row(str(year))}
 if not blind and who!="" and year!="" and m("copyright",d:false){v(13.8pt);row([© #year #who])}
 v(13.8pt)
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:6pt)
 counter(page).update(2)
 {
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  if who!="" and m("defense_date")!="" {[#who defended this #lower(form) on #m("defense_date").];linebreak()}
  [The members of the supervisory committee were:]
  let co=m("cochair")!=""
  let roster=if blind{()}else{
   (((m("chair"),[Professor #if co{[Co-Directing]}else{[Directing]} #form]),(m("cochair"),[Professor Co-Directing #form]),(m("representative"),[University Representative]))+
   lines(m("members")).filter(x=>x not in (m("chair"),m("cochair"),m("representative"))).dedup().map(name=>(name,[Committee Member])))
  }
  let rr=roster.filter(x=>x.first()!="")
  v(1fr)
  pad(left:180pt,{
   for (i,(nm,role)) in rr.enumerate(){
    if i>0{v(if rr.len()>5{12pt}else{20.7pt})}
    block(width:100%,above:0pt,below:0pt,breakable:false,[#nm#linebreak()#role])
   }
  })
  v(1fr)
  if not blind and rr.len()>0 {
   [The Graduate School has verified and approved the above-named committee members, and certifies that the #lower(form) has been approved in accordance with university requirements.]
  }
  v(68pt)
 }
 flip()
 if not blind and s("dedication")!=[]{v(1fr);row(emph(s("dedication")));v(1fr);flip()}
 if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGMENTS],s("acknowledgements"),listed:false)}
 let compact(x)=one(x)
 let first-sentence(c)={
  let parts(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(parts).join()}else if c.has("body"){parts(c.body)}else{""}
  let t=parts(c)
  let sentence=t.split(". ")
  if sentence.len() < 2 {c}else{sentence.first()+"."}
 }
 let outline-block(sel,depth:none,figs:false)={
  set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show outline.entry:e=>context {
   let el=e.element
   let loc=el.location()
   show linebreak: if el.func()==heading and el.level==1 {[: ]} else {[ ]}
   let title=if figs{first-sentence(el.caption.body)}else{e.body()}
   let body=[#title #box(width:1fr,repeat[.]) #e.page()]
   block(width:100%,above:0pt,below:15.6pt,breakable:false,one(link(loc,e.indented(e.prefix(),body))))
  }
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 front([TABLE OF CONTENTS],{v(17pt);outline-block(heading,depth:toc-depth)},listed:false)
 let list(k,t)=context{
  let sel=figure.where(kind:k)
  if query(sel).filter(a=>a.outlined).len()>1{front(t,{v(17pt);outline-block(sel,figs:true)})}
 }
 list(table,[LIST OF TABLES]);list(image,[LIST OF FIGURES])
 if s("abbreviations")!=[]{front([LIST OF ABBREVIATIONS],one(s("abbreviations")))}
 if s("symbols")!=[]{front([LIST OF SYMBOLS],one(s("symbols")))}
 front([ABSTRACT],s("abstract"))
 set page(numbering:"1",footer:folio("1"),footer-descent:6pt)
 counter(page).update(1)
 show heading.where(level:2): it=>align(center,it)
 show heading.where(level:4):set text(style:"italic")
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[. ])
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true,above:base,below:base)
  show figure.where(kind:table): f => context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header { f }
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let table-width=if equal {468pt} else {measure(t,width:468pt).width}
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
          block(width:table-width,above:0pt,below:0pt,one([Table #num - continued]))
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
 show figure.where(kind:image):it=>if it.placement==none{block(above:base,below:base,it)}else{it}
 show quote.where(block:true):q=>one(q)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let depth(x)=x.fields().at("level",default:auto)
 let top(x)=x.func()==heading and (depth(x)==1 or (depth(x)==auto and x.fields().at("depth",default:1)==1))
 let group(slot,appendix:false)={
  let sequence=seq(s(slot))
  if appendix and sequence.any(top) {
   let first=sequence.position(top)
   let prefix=sequence.slice(0,first)
   let k=prefix.enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
   let at=if k!=none and prefix.at(k).func()==(context []).func(){k}else{first}
   // Keep the software heading anchor ahead of the generated title; actual introduction comes after it.
   sequence=prefix.slice(at)+(sequence.at(first),)+prefix.slice(0,at)+sequence.slice(first+1)
  }
  let count=0
  let subs=(0,0,0,0,0)
  if appendix and not sequence.any(top) {
   count=1;flip();big([APPENDIX A])
  }
  for x in sequence{
   if top(x) {
    count+=1;subs=(0,0,0,0,0);flip()
    let no=if appendix {[APPENDIX #numbering("A",count)]}else{[CHAPTER #count]}
    {
     set par(first-line-indent:0pt,leading:18.2pt,spacing:base)
     big([#no#linebreak()#upper(x.body)],source:x)
    }
   } else if x.func()==heading and ol=="numbered" {
    let lev=if depth(x)==auto{x.fields().at("depth",default:2)}else{depth(x)}
    let at=calc.min(4,calc.max(0,lev - 2))
    let pre=if appendix{numbering("A",calc.max(1,count))}else{str(calc.max(1,count))}
    subs.at(at)+=1
    for j in range(at + 1,subs.len()){subs.at(j)=0}
    let number=( (pre,) + subs.slice(0,at + 1).map(str)).join(".")
    keep-label(x,heading(level:lev,numbering:none,[#number #x.body]))
   }else{x}
  }
 }
 group("body")
 if s("appendix")!=[]{group("appendix",appendix:true)}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
  flip();big([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if not blind and s("biography")!=[]{flip();big([BIOGRAPHICAL SKETCH]);s("biography")}
}
