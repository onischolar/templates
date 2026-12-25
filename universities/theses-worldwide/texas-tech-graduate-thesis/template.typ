#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let plain(x)=if x.func()==[ ].func(){" "}else if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join("")}else if x.has("body"){plain(x.body)}else{""}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let doc=m("degree-type",d:"master")=="doctoral"
 let work=if doc{"Dissertation"}else{"Thesis"}
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let prev=if blind{""}else{m("previous-degree")}
 let chair=if blind{""}else{m("chair")}
 let dean=if blind{""}else{m("dean")}
 let committee=if blind{()}else{m("committee").split(regex("\\s*\\n\\s*")).filter(z)}
 let year=m("graduation-year")
 let date=m("graduation-date")
 let major=m("major")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let f=latin-serif.slice(0,2)
 let dp=if m("line-spacing",d:"double")=="one-half"{20.7pt}else{27.6pt}
 let sp=13.8pt
 let gap=dp - 12pt
 let lm=if m("left-margin",d:"wide")=="wide"{108pt}else{72pt}
 let wd=540pt - lm
 let phase=state("ttu-folio",0)
 let scope=state("ttu-scope","")
 let chapter=state("ttu-chapter",0)
 let numbered=m("decimal-subheads",d:true)
 let tables-at-top=m("figure-caption",d:"below")=="above"
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,lang:"en",region:"US",fill:black,top-edge:11.2pt,bottom-edge:.8pt)
 set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
 show link:set text(fill:black)
 let prose(t,a:left,p:sp,b:false,fnt:f,sz:12pt,ital:false)={
  set text(font:fnt,size:sz,top-edge:sz - .8pt,bottom-edge:.8pt,weight:if b{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"})
  set par(leading:calc.max(0pt,p - sz),spacing:0pt,first-line-indent:0pt,justify:false)
  align(a,t)
 }
 let row(t,a:center,p:sp,b:false,fnt:f,sz:12pt,ital:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b,fnt:fnt,sz:sz,ital:ital))
 let advance(t,h)=context{
  let q=row(t)
  let y=measure(q,width:wd).height
  q;v(calc.max(0pt,h - y))
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:(left:lm,right:1in,top:1in,bottom:1in),
   header-ascent:26pt,footer-descent:24.5pt,
   header:context {
    let start=query(<ttu-header-start>).first(default:none)
    if start!=none and here().page() >= start.location().page(){row(("Texas Tech University",name,date).filter(z).join(", "),a:right,p:sp,sz:11pt)}
   },
   footer:context {let p=phase.get();if p in (1,2){row(counter(page).display(if p==1{"i"}else{"1"}))}})
 let head(t,level:1,outline:true,mark:[],old:none)=tagged-h(old,heading(level:level,outlined:outline,supplement:mark,numbering:none,t))
 set heading(numbering:none)
 show heading: e=>{
  let pref=e.supplement
  let st=pref!=auto and pref!=none and pref!=[]
  if e.level==1{
   let t=if st{[#upper(pref)#linebreak()#upper(e.body)]}else{upper(e.body)}
   block(width:100%,above:0pt,below:gap,sticky:true,row(t,p:sp,b:true))
  }else{
   let t=if st{[#pref #e.body]}else{e.body}
   block(width:100%,above:gap,below:gap,sticky:true,row(t,a:left,p:sp,b:true,fnt:if e.level==2{latin-sans.slice(0,2)}else{f},ital:e.level>=3))
  }
 }
 {
  v(19.8pt)
  advance(title,69pt)
  advance(if blind{[]}else{[by]},27.6pt)
  advance((name,prev).filter(z).join(", "),27.6pt)
  advance([A #work],27.6pt)
  advance([In],27.6pt)
  advance(major,41.4pt)
  advance([Submitted to the Graduate Faculty#linebreak()of Texas Tech University in#linebreak()Partial Fulfillment of#linebreak()the Requirements for#linebreak()the Degree of],82.8pt)
  advance(upper(degree),41.4pt)
  let team=if z(chair){([#chair#linebreak()Chair of the Committee],)+committee.map(x=>[#x])}else{committee.map(x=>[#x])}
  advance([Approved],27.6pt)
  context {
    let members=team.map(x=>row(x)).join(v(13.8pt))
    let y=measure(members,width:wd).height
    if y > 124pt {advance(team.join(linebreak()),138pt)}else{members;v(calc.max(0pt,138pt - y))}
  }
  if z(dean){advance([#dean#linebreak()Dean of the Graduate School],41.4pt)}
  else{v(41.4pt)}
  row(date)
 }
 flip()
 if not blind and (z(year) or z(name)){
  align(center+horizon,row([Copyright#if z(year){[ #year]}#if z(name){if z(year){[, ]}else{[ ]};name}]))
  flip()
 }
 phase.update(1)
 counter(page).update(2)
 [#metadata("ttu-header-start") <ttu-header-start>]
 let leader=box(width:1fr,pdf.artifact(repeat([.],gap:1.05pt)))
 let list-row(t,p,left-pad:0pt)=block(width:100%,above:0pt,below:gap,breakable:false,pad(left:left-pad, prose([#t#h(4pt)#leader#h(4pt)#p])))
 if not blind and has(s("acknowledgements")){
  head([Acknowledgments]);s("acknowledgements");flip()
 }
 context{
  let ents=query(heading.where(outlined:true))
  if ents.len()>0{
  head([Table of Contents],outline:false)
  let first=true
  for e in ents{
   let loc=e.location()
   let fb=phase.at(loc)==1
   let raw=e.supplement
   let tag=if raw==none or raw==auto or raw==[]{""}else{plain(raw)}
   let app=tag.starts-with("Appendix")
   if app and tag!="Appendix" and first{first=false;block(width:100%,above:0pt,below:gap,prose([APPENDICES]))}
   let t=if app{if tag=="Appendix"{[Appendix: #e.body]}else{[#tag.slice(9). #e.body]}}else if tag.starts-with("Chapter "){[#tag.slice(8). #e.body]}else if tag!=""{[#tag #e.body]}else{e.body}
   let pn=numbering(if fb{"i"}else{"1"},counter(page).at(loc).first())
   list-row(link(loc,if e.level==1{upper(t)}else{t}),pn,left-pad:if e.level>1{(e.level - 1)*18pt}else{0pt})
  }
  flip()
  }
 }
 if has(s("abstract")){head([Abstract]);s("abstract");flip()}
 let seen-number(e)={
  let loc=e.location()
  let a=scope.at(loc)
  let i=chapter.at(loc)
  let j=e.caption.counter.at(loc).first()
  if a!=""{[#a.#j]}else if numbered and i > 0{[#i.#j]}else{[#j]}
 }
 let mkf(kind)=figure.where(kind:kind,outlined:true)
 context{
  let ta=query(mkf(table)).filter(x=>x.caption!=none)
  let fi=query(mkf(image)).filter(x=>x.caption!=none)
  for (xx,cap,kind) in ((ta,[List of Tables],table),(fi,[List of Figures],image)){
   if xx.len()>2 or xx.any(x=>scope.at(x.location())!=""){
    head(cap)
    for e in xx{
     let loc=e.location()
     let no=seen-number(e)
     list-row([#box(width:36pt,no)#link(loc,e.caption.body)],numbering("1",counter(page).at(loc).first()))
    }
    flip()
   }
  }
 }
 if has(s("symbols")){
  head(m("symbols-title",d:"List of Abbreviations"));s("symbols");flip()
 }
 let main=[]
 let pref=[]
 let pre=false
 for x in parts(s("body")){
  if lev(x)==1{pre=lower(plain(x.body).replace(regex("^\\s+|\\s+$"),""))=="preface";if not pre{main+=x}}
  else if pre{pref+=x}else{main+=x}
 }
 if has(pref){head([Preface]);pref;flip()}
 phase.update(2)
 counter(page).update(1)
 let fig-no(n)={
  let a=scope.get()
  let k=chapter.get()
  if a!=""{[#a.#n]}else if numbered and k>0{[#k.#n]}else{[#n]}
 }
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(t))
 show figure.caption:e=>context{capline([#e.supplement #e.counter.display(e.numbering). #e.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:fig-no,gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:fig-no,gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:if tables-at-top{top}else{bottom})
 show figure.where(kind:image):it=>if it.placement==none{block(above:dp,below:dp,it)}else{it}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set math.equation(numbering:fig-no)
 let reset(force:false)={
  if numbered or force{
   counter(figure.where(kind:table)).update(0)
   counter(figure.where(kind:image)).update(0)
   counter(math.equation).update(0)
  }
 }

 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   block(above:dp,below:dp,breakable:false,f0)
  }else if measure(t,width:wd).height+62pt<=648pt{
   block(above:dp,below:dp,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let cols=if t.columns.all(x=>x==auto){range(n).map(_=>1fr)}else{t.columns}
   let more=table.cell(colspan:n,inset:0pt,stroke:none,context{
     if here().page()>f0.location().page(){pdf.artifact(block(inset:(bottom:8pt),capline([Table #seen-number(f0). Continued])))}
   })
   args.insert("columns",cols)
   args.insert("stroke",(_x,y)=>(bottom:if y>1{.45pt}))
   block(above:dp,below:dp,width:100%,breakable:true,{
    block(width:100%,above:0pt,below:8pt,sticky:true,f0.caption)
    table(..args,table.header(more,table.hline(stroke:.5pt),..headers.first().children,table.hline(stroke:.45pt)),..elems.filter(x=>x.func()!=table.header))
    if bits.len()>1{bits.slice(1).join()}
   })
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):set par(leading:gap,spacing:gap,first-line-indent:0pt)
 let ix=(0,0,0,0,0,0,0)
 let ii=0
 let first=true
 let endnotes=[]
 let notes=false
 for x in parts(main){
  let k=lev(x)
  if k==1 and lower(plain(x.body).replace(regex("^\\s+|\\s+$"),"")) in ("endnotes","notes"){notes=true}
  else if notes{endnotes+=x}
  else if k==1{
   if not first{flip()};first=false
   ii+=1
   chapter.update(ii)
   scope.update("")
   reset()
   ix=(0,0,0,0,0,0,0)
   head(x.body,mark:text("Chapter "+numbering("I",ii)),old:x)
  }else if k > 1{
   let d=calc.min(k,7)
   ix.at(d - 2)+=1
   for j in range(d - 1,7){ix.at(j)=0}
   let tag=if numbered{text(((str(calc.max(1,ii)),)+ix.slice(0,d - 1).map(str)).join("."))}else{[]}
   head(x.body,level:d,mark:tag,outline:d<=3,old:x)
  }else{
   if has(x){first=false}
   x
  }
 }
 if has(endnotes){flip();head([Notes]);endnotes}
 if has(s("bibliography")){
  flip()
  head(m("reference-title",d:"Bibliography"))
  render-bib(s("bibliography"),size:12pt,leading:sp - 12pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=none
  let acc=[]
  let groups=()
  let anchors=()
  let started=false
  for x in parts(s("appendix")){
   if lev(x)==1{
    let kids=parts(acc)
    let a=if kids.len()>0 and repr(kids.last().func())=="context"{(kids.pop(),)}else{()}
    if started{groups.push((ttl,anchors,kids.join()));acc=[]}else{acc=kids.join()}
    started=true;ttl=x;anchors=a
   }else{acc+=x}
  }
  if started or has(acc){groups.push((ttl,anchors,acc))}
  for (i,g) in groups.enumerate(){
   flip()
   let a=numbering("A",i+1)
   scope.update(a)
   reset(force:true)
   let prefix=if groups.len()==1{[Appendix]}else{[Appendix #a]}
   g.at(1).join()
   if g.first()!=none{head(g.first().body,mark:prefix,old:g.first())}else{head(prefix)}
   for x in parts(g.last()){if lev(x) > 0{head(x.body,level:calc.max(2,lev(x)),outline:false,old:x)}else{x}}
  }
 }
}
