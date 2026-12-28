#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let blind=g("is_blind",d:false)
 let names=if blind{()}else{g("authors",d:()).map(a=>a.name)}
 let who=names.join(", ")
 let title=g("title")
 let form=if g("kind")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=g("degree",d:if form=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"})
 let chair=if blind{""}else{g("chair")}
 let committee=if blind{()}else{g("committee").split("\n").filter(x=>x!="")}
 let roster=(if chair!=""{(chair+", CHAIR",)}else{()})+committee
 let named=g("chapters",d:"numbered")=="named"
 let lead=15.6pt
 let one=1.8pt
 let flip()=pagebreak(weak:true)
 let flat(c,spacing:one)={set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,flat(c)))
 let folio(style)=context align(center,move(dy:11.4pt,box(counter(page).display(style))))

 let preserve-heading(old, new) = { let tag=if old==none{none}else{old.at("label",default:none)}; if tag==none{new}else{[#new#tag]} }
 let h1(t,listed:true,source:none)=align(center,preserve-heading(source,heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)))
 let major(t,listed:true)={
  v(72pt)
  h1(t,listed:listed)
 }
 let chapter-number=state("uab-chapter",0)
 let roman=state("uab-folio","i")
 let appendix-number=state("uab-app",0)
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:"i",header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:lead,spacing:lead,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:one)
 show heading:set block(above:lead,below:lead,sticky:true)
 show heading.where(level:2):it=>align(center,it)
 show heading.where(level:3):it=>align(left,emph(it))
 show link:set text(fill:black)
 let intro=row([A #upper(form)])
 let stmt=row([Submitted to the graduate faculty of The University of Alabama at Birmingham,#linebreak()in partial fulfillment of the requirements for the degree of#linebreak()#degree])
 let date=g("year")
 context{
  let title-line=row(upper(title))
  let panel=if roster.len()>0{row(roster.map(upper).map(x=>[#x]).join(linebreak()))}else{[]}
  let h(c)=measure(c,width:432pt).height
  v(82pt);title-line
  if who not in (none, ""){v(calc.max(34pt,96.6pt - h(title-line)));row([by]);v(15.6pt);row(upper(who))}
  if roster.len()>0{v(calc.max(12pt,27.2pt));panel}
  v(1fr)
  intro;v(15.6pt);stmt;v(15.6pt);row([BIRMINGHAM, ALABAMA]);v(15.6pt);row(date);v(18pt)
 }
 flip()
 if not blind and g("copyright_year")!=""{
  v(1fr);row([Copyright by#linebreak()#who#linebreak()#g("copyright_year")]);v(15.8pt);flip()
 }
 set page(footer:folio("i"),footer-descent:10pt)
 row(upper(title))
 if who not in (none, ""){v(15.6pt);row(who)}
 if g("program")!=""{v(15.6pt);row(g("program"))}
 h1([ABSTRACT]);s("abstract")
 let keys=g("keywords_list",d:())
 if keys.len()>0{block(sticky:false,above:43.2pt,below:0pt,flat([Keywords: #keys.join(", ")]))}
 flip()
 if not blind and s("dedication")!=[]{major([DEDICATION]);s("dedication");flip()}
 if not blind and s("acknowledgements")!=[]{major([ACKNOWLEDGMENTS]);s("acknowledgements");flip()}
 let ol-row(t,loc,indent:0pt,space:0pt)=block(width:100%,above:space,below:0pt,breakable:false,
  flat(pad(left:indent,[#link(loc,t)#h(.5em)#box(width:1fr,pdf.artifact(repeat(gap:1.1pt,[.])))#h(.45em)#link(loc,numbering(roman.at(loc),counter(page).at(loc).first(default:1)))])))
 let folio-label(t)=block(width:100%,above:0pt,below:0pt,align(right,flat(t)))
 major([TABLE OF CONTENTS],listed:false)
 folio-label([Page])
 context{
  let on=false
  let ap-on=false
  for e in query(heading.where(outlined:true)).filter(x=>x.level<=3){
   let loc=e.location()
   let c=chapter-number.at(loc)
   let a=appendix-number.at(loc)
   if not named and c>0 and not on{block(width:100%,above:lead,below:0pt,[CHAPTER]);on=true}
   if a>0 and not ap-on{block(width:100%,above:lead,below:0pt,[APPENDIX]);ap-on=true}
   let t=if e.level==1 and c>0 and not named{[#c. #e.body]}else if e.level==1 and a>0{[#numbering("A",a). #e.body]}else{e.body}
   ol-row(t,loc,indent:if e.level>1 {36pt*(e.level - 1)}else if a>0 or (c>0 and not named){12pt}else{0pt},space:if e.level==1{lead}else{one})
  }
 }
 let lists(k,t,label)=context{
  let rule=figure.where(kind:k,outlined:true)
  let found=query(rule).filter(x=>x.caption!=none)
  if found.len()>0{
   flip();major(t)
   block(width:100%,above:0pt,below:lead,flat([#label#box(width:1fr)Page]))
   for x in found{
    let loc=x.location()
    let n=numbering(x.numbering,..x.counter.at(loc))
    ol-row([#n#h(14pt)#x.caption.body],loc,space:lead)
   }
  }
 }
 lists(table,[LIST OF TABLES],[Table])
 lists(image,[LIST OF FIGURES],[Figure])
 if s("abbreviations")!=[]{flip();major([LIST OF ABBREVIATIONS]);s("abbreviations")}
 flip()
 set page(numbering:"1",footer:folio("1"),footer-descent:10pt)
 counter(page).update(1)
 roman.update("1")
 set table(align:left+top,stroke:(_,y)=>if y==0{(top:.7pt,bottom:.5pt)}else{none})
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true,above:27.6pt,below:27.6pt)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flat(c)))
 show footnote.entry:set text(size:12pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
 show quote.where(block:true):q=>flat(pad(x:36pt,q))
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 let ch=0
 let previous-heading=false
 for x in seq(s("body")){
  if top(x){
   ch+=1;flip();chapter-number.update(ch);v(72pt)
   if not named{row([CHAPTER #ch])}
   h1(upper(x.body),source:x);previous-heading=true
  }else if x.func()==heading{
   show heading:set block(above:if previous-heading{lead}else{43.2pt})
   x
   previous-heading=true
  }else{
   x
   if x.func() not in (parbreak,[ ].func(),metadata,(context []).func()) {previous-heading=false}
  }
 }
 chapter-number.update(0)
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();major([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:one,entry-spacing:lead,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  show figure:set figure(outlined:false)
  let a=0
  let items=seq(s("appendix"))
  let first=items.position(top)
  if first!=none and first>0{
   let intro=items.slice(0,first)
   let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
   items=anchor+(items.at(first),)+intro+items.slice(first+1)
  }
  if not items.any(top){flip();a=1;appendix-number.update(a);v(82pt);h1([APPENDIX A]);flip()}
  for x in items{
   if top(x){
    a+=1;flip();appendix-number.update(a);v(82pt)
    row([APPENDIX #numbering("A",a)]);v(15.6pt);h1(upper(x.body),source:x);flip()
   }else{x}
  }
 }
}
