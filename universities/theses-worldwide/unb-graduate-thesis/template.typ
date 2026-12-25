#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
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
 let doc=m("work",d:"thesis")
 let work=if doc=="dissertation"{"Dissertation"}else if doc=="report"{"Report"}else{"Thesis"}
 let degree=m("degree",d:if doc=="dissertation"{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let date=m("submission-date")
 let year=m("graduation-year")
 let f=latin-serif.slice(0,2)
 let pd=27.6pt
 let ps=13.8pt
 let dx=pd - 11.2pt
 let wd=432pt
 let phase=state("unb-folio",0)
 let footer-align=if m("folio-alignment",d:"center")=="right"{right}else{center}
 let caption-align=left
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,top-edge:11.2pt,bottom-edge:.8pt,lang:"en",region:"CA",fill:black)
 set par(leading:dx,spacing:dx+12pt,first-line-indent:0pt,justify:false)
 show link:set text(fill:black)
 let prose(t,a:left,p:ps,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(leading:p - 11.2pt,spacing:0pt,first-line-indent:0pt,justify:false)
  align(a,t)
 }
 let row(t,a:center,p:ps,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let advance(t,h,p:ps)=context{
  let q=row(t,p:p)
  let y=measure(q,width:wd).height
  q;v(calc.max(0pt,h - y))
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,
   footer-descent:22.2pt,footer:context{
    let k=phase.get()
    if k in (1,2){row(counter(page).display(if k==1{"i"}else{"1"}),a:footer-align)}
   })
 let vals(k)=if blind{()}else{m(k).split(regex("\\s*\\n\\s*")).filter(z)}
 let mark(k,t)=metadata(("unb-entry",k,t))
 let head(t,k:"section",original:none)={mark(k,t);let h=heading(level:1,outlined:false,numbering:none,supplement:[],t);if original==none{h}else{labelled-heading(original,h)}}
 set heading(numbering:none)
 show heading:e=>{
  let h=if e.level==1 {row(e.body,p:ps,b:true)}else{row(if e.level > 2{emph(e.body)}else{e.body},a:left,p:ps,b:true)}
  block(width:100%,above:if e.level==1{0pt}else{dx},below:if e.level==1{21pt}else{dx},sticky:true,if e.level==1{pad(top:1.9pt,h)}else{h})
 }
 if z(m("front-quote")){
  align(center+horizon,row(emph(m("front-quote")),p:pd));flip()
 }
 {
  v(57.8pt)
  advance(title,26.6pt,p:pd)
  advance(if blind{[]}else{[by]},25.8pt)
  advance(name,25.8pt)
  let prev=vals("previous-degrees")
  advance(prev.map(x=>[#x]).join(linebreak()),51.6pt)
  advance([A #work Submitted in Partial Fulfillment#linebreak()of the Requirements for the Degree of],39.6pt)
  advance(degree,25.8pt)
  advance([in the Graduate Academic Unit of #m("academic-unit")],51.6pt)
  let supervisors=vals("supervisors")
  let chair=vals("board-chair")
  let board=chair.map(x=>[#x, Chair])+vals("examining-board").map(x=>[#x])
  let external=vals("external-examiner")
  let box-rows=(
   ([Supervisor#if supervisors.len() > 1{[s]}:],supervisors.map(x=>[#x]).join(linebreak())),
   ([Examining Board:],board.join(linebreak())),
  )+if doc=="dissertation"{(([External Examiner:],external.map(x=>[#x]).join(linebreak())),)}else{()}
  let signed=grid(columns:(108pt,1fr),align:left+top,row-gutter:13.8pt,
    ..box-rows.map(p=>(row(p.first(),a:left,b:true),row(p.last(),a:left,p:19.8pt))).flatten())
  context{signed;let height=measure(signed,width:wd).height;v(calc.max(0pt,168.6pt-height))}
  advance([This #lower(work) is accepted by the Dean of Graduate Studies],83.4pt)
  advance(smallcaps("The University of New Brunswick"),25.8pt)
  advance(date,25.8pt)
  if not blind and (z(name) or z(year)){row([© #name#if z(year){[, #year]}])}
 }
 flip()
 phase.update(1)
 counter(page).update(2)
 if has(s("abstract")){head([Abstract]);s("abstract");flip()}
 if not blind and z(m("dedication")){head([Dedication]);m("dedication");flip()}
 let body=[]
 let pref=[]
 let gloss=[]
 let endnote=[]
 let mode="body"
 for x in parts(s("body")){
  if lev(x)==1{
   let t=lower(plain(x.body).replace(regex("^\\s+|\\s+$"),""))
   mode=if t=="preface"{"preface"}else if t=="glossary"{"glossary"}else if t in ("endnotes","end notes"){"endnotes"}else{"body"}
   if mode=="body"{body+=x}
  }else if mode=="preface"{pref+=x}
  else if mode=="glossary"{gloss+=x}
  else if mode=="endnotes"{endnote+=x}
  else{body+=x}
 }
 if has(pref){head([Preface]);pref;flip()}
 if not blind and has(s("acknowledgements")){
  head([Acknowledgements]);s("acknowledgements");flip()
 }
 let dots=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let ln(t,n,indent:0pt)=block(width:100%,above:0pt,below:6pt,breakable:false,pad(left:indent,prose({t; if n!=none{h(3pt);dots;h(3pt);n}})))
 let markers()=query(metadata).filter(e=>repr(e.value).match(regex("^\\(\\s*\"unb-entry\"\\s*,"))!=none)
 let printed(loc)={
  let k=phase.at(loc)
  if k==0{none}else{numbering(if k==1{"i"}else{"1"},counter(page).at(loc).first())}
 }
 head([Table of Contents])
 context{
  let chunks=(markers()+query(heading.where(outlined:true))).sorted(key:e=>{let p=e.location().position();(p.page,p.y,p.x)})
  for e in chunks{
   let loc=e.location()
   let h=e.func()==heading
   let t=if h{e.body}else{e.value.last()}
   ln(link(loc,t),printed(loc),indent:if h and e.level > 1{18pt*(e.level - 1)}else{0pt})
  }
 }
 flip()
 context{
  for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])){
   let entries=query(figure.where(kind:kind,outlined:true)).filter(e=>e.caption!=none)
   if entries.len() > 0{
    head(t)
    for e in entries{
     let l=e.location()
     let n=numbering(e.numbering,..e.caption.counter.at(l))
     ln(link(l,[#e.supplement #n. #e.caption.body]),printed(l))
    }
    flip()
   }
  }
  let apps=markers().filter(x=>x.value.at(1)=="appendix")
  if apps.len() > 0{
   head([List of Appendices])
   for e in apps{let l=e.location();ln(link(l,e.value.last()),printed(l))}
   flip()
  }
 }
 if has(s("symbols")){head(m("symbols-title",d:"List of Symbols, Nomenclature, or Abbreviations"));s("symbols");flip()}
 phase.update(2)
 counter(page).update(1)
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(t,a:caption-align))
 show figure.caption:e=>context{capline([#e.supplement #e.counter.display(e.numbering). #e.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1",gap:ps)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1",gap:ps)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.where(kind:image):e=>if e.placement==none{block(above:pd,below:pd,e)}else{e}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)

 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   block(above:pd,below:pd,breakable:false,f0)
  }else if measure(t,width:wd).height+62pt<=648pt{
   block(above:pd,below:pd,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{wd}else{measure(t,width:wd).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("unb-table",f0.location())
   show table.cell: c=>context{
    let is-head=c.y==0
    if not is-head {
      block(width:100%,above:0pt,below:0pt,{
       c
       place(bottom+left,dy:4pt,pdf.artifact(line(length:100%,stroke:.45pt)))
      })
    }
    else{
     set align(left+top)
     let anchor=query(metadata).find(x=>x.value==token)
     let carry=anchor!=none and here().page() > anchor.location().page()
     let no=f0.caption.counter.at(f0.location()).first()
     let label=block(width:w,above:0pt,below:0pt,capline([Table #no. Continued]))
     let extra=if carry{measure(label,width:w).height+8pt}else{0pt}
     block(width:100%,above:0pt,below:0pt,{
      if c.x==0 {
       if carry{place(top+left,dx:0pt,pdf.artifact(label))}
       place(top+left,dx:0pt,dy:extra - 4pt,pdf.artifact(line(length:w,stroke:.5pt)))
       place(top+left,dx:0pt,dy:extra+hh+8pt,pdf.artifact(line(length:w,stroke:.45pt)))
      }
      if carry{v(extra,weak:false)}
      c
     })
    }
   }
   args.insert("columns",cols)
   args.insert("stroke",none)
   block(above:pd,below:pd,width:100%,breakable:true,{
    block(width:100%,above:0pt,below:8pt,sticky:true,{metadata(token);f0.caption})
    table(..args,..elems)
    if bits.len() > 1{bits.slice(1).join()}
   })
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:ps - 11.2pt,spacing:ps - 11.2pt)
 show quote.where(block:true):set par(first-line-indent:0pt,leading:ps - 11.2pt,spacing:dx)
 let c=0
 let first=true
 for x in parts(body){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false;c+=1
   let w=if lower(plain(x.body)).starts-with("chapter "){x.body}else{[Chapter #c: #x.body]}
   head(w,k:"chapter",original:x)
  }else if k > 1{labelled-heading(x,heading(level:k,numbering:none,outlined:k<=3,supplement:[],x.body))}
  else{if has(x){first=false};x}
 }
 if has(endnote){flip();head([Endnotes]);endnote}
 if has(s("bibliography")){
  flip();head(m("bibliography-title",d:"Bibliography"))
  render-bib(s("bibliography"),size:12pt,leading:ps - 11.2pt,entry-spacing:dx,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[]
  let acc=()
  let anchor=[]
  let seen=false
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{

    if seen{groups.push((ttl,acc,anchor));acc=()}
    ttl=x;anchor=[];seen=true
   }else{acc.push(x)}
  }
  if seen or acc.len()>0{groups.push((ttl,acc,anchor))}
  for (i,(ttl,acc,anchor)) in groups.enumerate(){
   flip();anchor
   let prefix=if groups.len()==1{[Appendix]}else{[Appendix #numbering("A",i+1)]}
   let t=if ttl.func()==heading{[#prefix: #ttl.body]}else{prefix}
   head(t,k:"appendix",original:if ttl.func()==heading{ttl}else{none})
   for x in acc{if lev(x) > 0{labelled-heading(x,heading(level:calc.max(2,lev(x)),numbering:none,outlined:false,supplement:[],x.body))}else{x}}
  }
 }
 if has(gloss){flip();head([Glossary]);gloss}
 if not blind and has(s("biography")){
  flip()
  phase.update(0)
  head([Curriculum Vitae],k:"cv")
  let author-text=if z(name){[Candidate’s Full Name: #name]}else{[]}
  if z(author-text){author-text;parbreak()}
  s("biography")
 }
}
