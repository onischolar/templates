#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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

 show:oni-academic-defaults
 let val(k,d:"")={let x=meta.at(k,default:d);if x==none or x==""{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let title=val("title")
 let blind=val("is_blind",d:false)
 let names=if blind{()}else{val("authors",d:()).map(a=>a.name)}
 let person=names.join(", ")
 let form=if val("kind")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=val("degree",d:if form=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"})
 let lead=("single":1.8pt,"one-half":8.7pt,"double":15.6pt).at(val("spacing"),default:15.6pt)
 let flip()=pagebreak(weak:true)
 let plain(c,space:lead)={set par(first-line-indent:0pt,leading:space,spacing:space,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,plain(c)))
 let heading1(c,listed:false)=align(center,heading(level:1,numbering:none,outlined:listed,c))
 let part(t,k)=if s(k)!=[]{heading1(t);s(k);flip()}
 let folio(fmt)=context align(center,move(dy:-4pt,box(counter(page).display(fmt))))
 set document(title:title,author:names)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set page(paper:"us-letter",margin:1in,numbering:"i",header:none,footer:none)
 set par(first-line-indent:(amount:36pt,all:true),leading:lead,spacing:lead,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt,leading:lead)
 show heading:set block(above:lead,below:lead,sticky:true)
 show link:set text(fill:black)
 row(title)
 v(1fr)
 row([A #form Presented for the#linebreak()#degree#linebreak()Degree#linebreak()The University of Tennessee, Knoxville])
 v(1fr)
 row(if person!="" and val("graduation")!=""{[#person#linebreak()#val("graduation")]}else if person!=""{person}else{val("graduation")})
 v(32pt)
 flip()
 set page(footer:folio("i"),footer-descent:24pt)
 if not blind and val("copyright_year")!=""{
  v(1fr)
  row([Copyright © #val("copyright_year") #person#linebreak()All rights reserved.])
  v(1fr);flip()
 }
 if not blind{part([Dedication],"dedication");part([Acknowledgments],"acknowledgements");part([Preface],"preface")}
 heading1([Abstract]);s("abstract");flip()
 let ol(sel,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:1.8pt,breakable:false,plain(e,space:1.8pt))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 heading1([Table of Contents]);ol(heading,depth:3);flip()
 context{
  let t=figure.where(kind:table,outlined:true)
  let f=figure.where(kind:image,outlined:true)
  if query(t).len()>=5{heading1([List of Tables]);ol(t);flip()}
  if query(f).len()>=5{heading1([List of Figures]);ol(f);flip()}
 }
 part([List of Attachments],"attachments")
 part([Nomenclature],"nomenclature")
 part([List of Abbreviations],"abbreviations")
 part([List of Symbols],"symbols")
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[: ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set block(above:12pt + lead,below:12pt + lead)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,plain(c,space:1.8pt)))
 show figure.where(kind:table):f=>context {
  set block(breakable:true)
  let t=f.body.fields().at("children",default:(f.body,)).first()
  let hd=t.fields().at("children",default:()).first(default:none)
  if f.caption==none or hd==none or hd.func()!=table.header{f}
  else {
   let n=t.columns.len()
   let equal=t.columns.all(x=>x==auto)
   let w=if equal{468pt}else{measure(t,width:468pt).width}
   set table(stroke:(_,y)=>if y==0{(bottom:.5pt)}else{none})
   show table.cell:cell=>context {
    let head=cell.y==0
    let continued=head and here().page()>f.location().page()
    let gap=if continued{23pt}else{0pt}
    block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
     if head and cell.x==0{
      if continued{place(top+left,pdf.artifact(block(width:w,plain([Table #numbering(f.numbering,..f.caption.counter.at(f.location())) continued],space:1.8pt))))}
      place(top+left,dy:gap,line(length:w,stroke:.85pt))
     }
     if continued{v(gap,weak:false)}
     cell
    })
   }
   f
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let tables=figure.where(kind:table)
 let images=figure.where(kind:image)
 let reset()={counter(tables).update(0);counter(images).update(0);counter(math.equation).update(0)}
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 let ch=0
 for x in seq(s("body")){
  if top(x){ch+=1;flip();reset();align(center,rehead(x,[Chapter #ch: #x.body]))}
  else{
   let n=calc.max(1,ch)
   set figure(numbering:k=>numbering("1.1",n,k))
   set math.equation(numbering:k=>[(#n.#k)])
   x
  }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();heading1([References],listed:true)
  render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:lead,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  flip()
  let a=0
  let original=seq(s("appendix"))
  let first=original.position(top)
  let items=if first==none{original}else{
   let prefix=original.slice(0,first);let anchor=prefix.last(default:none)
   let anchored=anchor!=none and anchor.func()==(context {}).func()
   (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
  }
  if not items.any(top){a=1;reset();heading1([Appendix A],listed:true)}
  for x in items{
   if top(x){if a>0{flip()};a+=1;reset();align(center,rehead(x,[Appendix #numbering("A",a): #x.body]))}
   else{
    let n=calc.max(1,a)
    set figure(numbering:k=>numbering("A-1",n,k))
    set math.equation(numbering:k=>[(#numbering("A-1",n,k))])
    x
   }
  }
 }
 if not blind and s("biography")!=[]{flip();heading1([Vita],listed:true);s("biography")}
}
