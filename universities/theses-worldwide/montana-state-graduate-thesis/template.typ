#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let g(k,d:"")={let x=meta.at(k,default:d);if x in ("",none){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let named=not g("is_blind",d:false)
 let names=if named {g("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}else{()}
 let author=names.join(", ")
 let title=g("title")
 let doctoral=g("kind",d:"doctoral")=="doctoral"
 let doc=if doctoral {"dissertation"}else{"thesis"}
 let degree=g("degree",d:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
 let trim=(top:98.8pt,bottom:72pt,left:72pt,right:72pt)
 let list-trim=(top:163.6pt,bottom:72pt,left:72pt,right:72pt)
 let flip()=pagebreak(weak:true)
 let single(c,indent:0pt,space:1.8pt)={set par(first-line-indent:indent,leading:1.8pt,spacing:space,justify:false);c}
 let centered(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let folio(fmt)=context {
  let first=if fmt=="1"{query(<montana-main-start>).first(default:none)}else{none}
  let n=if fmt=="i"{here().page()-1}else if first==none{counter(page).get().first()}else{here().page()-first.location().page()+1}
  align(center,numbering(fmt,n))
 }
 let heading-line(t,listed:true,original:none)=align(center,{let h=heading(t,level:1,numbering:none,outlined:listed,bookmarked:true);if original==none{h}else{labelled-heading(original,h)}})
 let part(t,c,listed:false)={
  show heading:set block(above:0pt,below:25.8pt,sticky:true)
  heading-line(t,listed:listed);c;flip()
 }
 let list-label(word)=block(width:100%,above:0pt,below:0pt,single([#word#box(width:1fr)Page]))
 let list-head()=context{
  align(center,numbering("i",here().page() - 1))
  let p=here().page()
  let start=query(<msu-list-start>).filter(x=>x.location().page()<=p).last(default:none)
  if start!=none {
   let kv=start.value
   let end=query(<msu-list-end>).find(m=>m.value==kv.first())
   if end!=none and p<=end.location().page(){
    if p>start.location().page(){
     place(top+left,dy:98.8pt,pdf.artifact(centered([#kv.first() CONTINUED])))
    }
    if kv.last()!="" {
     place(top+left,dy:136.6pt,pdf.artifact(list-label(kv.last())))
    }
   }
  }
 }
 let make-list(t,sel,tag:"",depth:none)={
  let toc=tag==""
  set page(margin:if toc{(top:136.6pt,bottom:72pt,left:72pt,right:72pt)}else{list-trim},header:list-head(),header-ascent:if toc{53.4pt}else{80.4pt})
  [#metadata((t,tag)) <msu-list-start>]
  place(top+left,dy:if toc{-37.8pt}else{-64.8pt},block(width:100%,above:0pt,below:0pt,heading-line(t,listed:false)))
  {
   show outline.entry:it=>context {
    let e=it.element
    let loc=e.location()
    let pref=if e.func()==heading and e.numbering!=none and it.level==1 {[#counter(heading).at(loc).first().]}else{it.prefix()}
    let body=if e.func()==heading and e.numbering!=none and it.level==1 {upper(it.body())}else{it.body()}
    show linebreak: [ ]
    let row=link(loc,it.indented(pref,[#body #box(width:1fr,repeat[.]) #it.page()]))
    let major=e.func()==heading and it.level==1
    block(width:100%,above:if major{13.8pt}else{0pt},below:if major{13.8pt}else if e.func()==heading{1.8pt}else if it.level==1{15.6pt}else{1.8pt},breakable:false,single(row))
   }
   outline(title:none,target:sel,depth:depth,indent:18pt)
  }
  [#metadata(t) <msu-list-end>]
  flip()
 }
 let pyramid(t,width:408pt)=context {
  let words=upper(t).split(" ").filter(x=>x!="")
  let measure-line(x)=measure(box(x)).width
  let partition(parts,start,n,limit)=if n==1{
   let z=words.slice(start).join(" ")
   if z!="" and measure-line(z)<=limit{(parts+(z,),)}else{()}
  }else{
   let fits=()
   for end in range(start+1,words.len() - n + 2){
    let z=words.slice(start,end).join(" ")
    let w=measure-line(z)
    if w<=limit{fits+=partition(parts+(z,),end,n - 1,w)}
   }
   fits
  }
  let best=()
  for i in range(1,calc.min(4,words.len())+1){
   if best.len()==0{
    let opts=partition((),0,i,width)
    if opts.len()>0 {
     let score(parts)=parts.map(l=>calc.pow((measure-line(l) - measure-line(parts.last()))/1pt,2)).sum()
     best=opts.sorted(key:score).first()
    }
   }
  }
  if best.len()>0{best.map(w=>[ #w ]).join(linebreak())}else{upper(t)}
 }
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
 let indent=(amount:36pt,all:true)
 set par(first-line-indent:indent,leading:15.6pt,spacing:15.6pt,justify:false)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"regular")
 show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt)
 show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:27.6pt,below:25.8pt,sticky:true)
 block(width:100%,height:149.2pt,above:0pt,below:0pt,align(center+bottom,block(width:408pt,align(center,{
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  pyramid(title)
 }))))
 context {
  let rows=(
   (51.6pt,[by]),(27.6pt,if author in (none, "") {box(height:12pt)}else{author}),
   (96.6pt,[A #doc submitted in partial fulfillment\ of the requirements for the degree]),
   (27.6pt,[of]),(27.6pt,degree),(27.6pt,[in]),(27.6pt,g("program")),
   (55.2pt,[MONTANA STATE UNIVERSITY\ Bozeman, Montana]),(55.2pt,g("acceptance_month")),
  )
  let g=rows.map(((pitch,c))=>(pitch,centered(if c==""{box(height:12pt)}else{c})))
  let total=g.map(x=>measure(x.last(),width:468pt).height).sum()
  let blanks=g.map(x=>x.first() - 12pt).sum()
  let ratio=calc.min(1,calc.max(0,(495.8pt - total)/blanks))
  for (p,c) in g{v((p - 12pt)*ratio,weak:false);c}
 }
 flip()
 v(163pt,weak:false)
 centered([©COPYRIGHT])
 v(13.8pt)
 centered([by])
 v(15.6pt)
 if author in (none, "") {centered(box(height:12pt))}else{centered(author)}
 v(15.6pt)
 centered(if named{g("copyright_year")}else{""})
 v(15.6pt)
 centered([All Rights Reserved])
 flip()
 set page(margin:trim,numbering:"i",header:folio("i"),header-ascent:15.6pt)
 counter(page).update(2)
 if named and has("dedication"){part([DEDICATION],single(s("dedication"),indent:indent))}
 if named and has("acknowledgements"){part([ACKNOWLEDGEMENTS],s("acknowledgements"))}
 if named and has("biography"){part([VITA],single(s("biography"),indent:indent))}
 if named and has("heritage"){part([AMERICAN INDIAN HERITAGE],single(s("heritage"),indent:indent))}
 context if query(heading.where(outlined:true)).len()>0{make-list("TABLE OF CONTENTS",heading.where(outlined:true))}
 context{
  let tables=figure.where(kind:table)
  let figures=figure.where(kind:image)
  if query(tables).any(x=>x.outlined){make-list("LIST OF TABLES",tables,tag:"Table")}
  if query(figures).any(x=>x.outlined){make-list("LIST OF FIGURES",figures,tag:"Figure")}
 }
 set page(margin:trim,numbering:"i",header:folio("i"),header-ascent:15.6pt)
 if has("glossary"){part([GLOSSARY],single(s("glossary"),space:15.6pt))}
 part([ABSTRACT],single(s("abstract"),indent:indent))
 set page(margin:trim,numbering:"1",header:folio("1"),header-ascent:15.6pt)
 counter(page).update(1)
 [#metadata(none)<montana-main-start>]
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.caption:set align(left)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,c))
 show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.where(kind:table):set block(width:100%,above:27.6pt,below:27.6pt,breakable:true)
 show figure.where(kind:table):f=>context {
  let spans = f.placement==none and oni-exceeds-page(f.body,columns:page.columns)
  let t=f.body.fields().at("children",default:(f.body,)).first()
  let hd=t.fields().at("children",default:()).first(default:none)
  if not spans or f.caption==none or hd==none or hd.func()!=table.header {f}
  else {
   let n=t.columns.len()
   let equal=t.columns.all(x=>x==auto)
   let w=if equal {468pt} else {measure(t,width:468pt).width}
   let hc=if equal {range(n).map(_=>1fr)} else {t.columns}
   let cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    let b=if x.func()==table.cell {a.at("body",default:[])} else {x}
    grid.cell(colspan:a.at("colspan",default:1),single(b))
   })
   let hh=measure(grid(columns:hc,inset:(x:0.7em,y:0pt),..cells),width:w).height
   set table(stroke:none)
   show table.cell:cell=>context {
    let head=cell.y==0
    let cont=head and here().page()>f.location().page()
    let label=if cont {
     let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
     block(width:w,above:0pt,below:0pt,align(left,single([Table #num Continued.])))
    } else {[]}
    let gap=if cont {measure(label,width:w).height+8pt}else{0pt}
    block(width:if equal {w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
     if head and cell.x==0 {
      if cont {place(top+left,pdf.artifact(label))}
      place(top+left,dy:gap,line(length:w,stroke:0.9pt))
      place(top+left,dy:gap+hh+8.4pt,line(length:w,stroke:0.5pt))
     }
     if cont {v(gap,weak:false)}
     single(cell)
    })
   }
   f
  }
 }
 show figure.where(kind:image):set block(width:100%,above:27.6pt,below:27.6pt)
 show figure.where(kind:image): it => {
   show grid: g => block(breakable:false,sticky:true,g)
   it
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):it=>block(above:15.6pt,below:15.6pt,pad(x:36pt,single(it)))
 let keys=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE")
 {
  set heading(numbering:(..n)=>[],outlined:true)
  counter(heading).update(0)
  show heading.where(level:1):it=>context{
   flip()
   let no=counter(heading).at(it.location()).first()
   block(width:100%,above:0pt,below:25.8pt,sticky:true,align(center,[CHAPTER #keys.at(no - 1,default:str(no))]))
   let contents=it.body.fields().at("text",default:none)
   block(width:100%,above:0pt,below:25.8pt,sticky:true,align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if contents==none{upper(it.body)}else{pyramid(contents)}
   }))
  }
  show heading.where(level:2):it=>align(center,underline(it))
  show heading.where(level:3):it=>context {
   let raw=it.body.fields().at("text",default:none)
   let chosen=if raw==none {none}else{
    let words=raw.split(" ").filter(x=>x!="")
    let width(x)=measure(box(x)).width
    let cuts=()
    if words.len()>1 and width(raw)>234pt{
     for k in range(1,words.len()){
      let a=words.slice(0,k).join(" ")
      let b=words.slice(k).join(" ")
      if width(a)<=234pt and width(b)<=234pt {cuts.push((a,b))}
     }
    }
    if cuts.len()>0{cuts.sorted(key:((a,b))=>calc.abs(width(a) - width(b))).first()}else{none}
   }
   block(width:50%,above:27.6pt,below:13.8pt,sticky:true,align(left,single(if chosen==none{underline(it.body)}else{[ #chosen.first()#linebreak()#underline(chosen.last()) ]})))
  }
  show heading.where(level:4):it=>underline(it.body) + (if it.body.fields().at("text",default:"").ends-with(".") or it.body.fields().at("text",default:"").ends-with(":"){[ ]}else{[. ]})
  let spaced = {
    let contents=s("body")
    for item in contents.at("children",default:(contents,)){
      if item.func()==heading and item.at("depth",default:item.at("level",default:1))==4{v(13.8pt)}
      item
    }
  }
  oni-run-in-headings(spaced,levels:(4,))
 }
 let divider(t,subtitle:none,anchor:none,original:none)={
  flip()
  v(220.8pt,weak:false)
  if anchor!=none{anchor}
  show heading:set par(leading:25.8pt,first-line-indent:0pt)
  heading-line(if subtitle!=none{[#t #linebreak()#subtitle]}else{t},original:original)
  flip()
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  if has("appendix"){divider([REFERENCES CITED])}else{
   flip();heading-line([REFERENCES CITED])
  }
  render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt)
 }
 if has("appendix"){
  let raw=s("appendix");let nodes=if raw.has("children"){raw.children}else{(raw,)}
  let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let multiple=nodes.filter(top).len()>1
  if multiple {divider([APPENDICES])}
  if not nodes.any(top){divider([APPENDIX])}
  let i=0;let first=nodes.position(top)
  for (idx,x) in nodes.enumerate(){
   if first!=none and idx < first{continue}
   if top(x){
    i+=1
    let lab=if multiple{[APPENDIX #numbering("A",i)]}else{[APPENDIX]}
    let prefix=if idx==first{nodes.slice(0,idx)}else{()}
    let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}else{none}
    divider(lab,subtitle:upper(x.body),anchor:anchor,original:x)
    {show heading:set heading(outlined:false);prefix.join()}
   }else{
    show heading:set heading(outlined:false)
    x
   }
  }
 }
}
