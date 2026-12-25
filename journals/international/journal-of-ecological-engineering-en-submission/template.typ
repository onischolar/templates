#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:12pt,w:"regular")=text(c,font:zh-serif,size:z,weight:w,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:70.82pt,top:63pt,bottom:70.82pt))
 set text(font:zh-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
 set par(leading:1.8pt,spacing:1.8pt,justify:true)
 let sec(c)=B(T(c,w:"bold"),above:13.8pt,below:1.8pt,sticky:true)
 B(align(left,T(meta.title,w:"bold")),below:7.8pt,sticky:true)
 if authors.len()>0{
  let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let us=authors.map(units).flatten()
  let ns=us.map(u=>u.name).dedup()
  let lab(n)=str(ns.position(x=>x==n)+1)
  let addr(n)={let u=us.find(v=>v.name==n and ok(v.at("name_en",default:"")));if u==none{n}else{u.name_en}}
  let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  B(align(left,authors.map(a=>{
   let mark=units(a).map(u=>u.name).dedup().map(lab).join(",")
   [#a.name#if mark!="" or a.at("corresponding",default:false){super(mark+(if a.at("corresponding",default:false){"*"}else{""}))}]
  }).join(", ")),below:7.8pt,sticky:ns.len()>0)
  for n in ns{B([#super(lab(n)) #addr(n)],above:1.8pt)}
  let ca=authors.filter(a=>a.at("corresponding",default:false) and ok(a.at("email",default:"")))
  if ca.len()>0{B([#sym.ast.op Corresponding author’s e-mail: #ca.map(a=>mail(a.email)).join(", ")],above:1.8pt)}
 }
 if ok(s("abstract")){
  B(T([Abstract],w:"bold"),above:7.8pt,below:7.8pt,sticky:true)
  s("abstract")
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{B([*Keywords:* #kw.join(", ")],above:7.8pt,below:13.8pt)}
 show heading:it=>{
  sec(if it.level==1{upper(it.body)}else{it.body})
 }
 set heading(numbering:none)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). ]}
  B(align(left,T(n+it.body,w:"bold")))
 }
 show table:set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt)
 set table(inset:(x:4pt,y:2pt),stroke:.5pt)
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){
  set par(first-line-indent:(amount:14.16pt,all:true))
  s("body")
 }
 if named and ok(s("acknowledgements")){sec([Acknowledgements]);s("acknowledgements")}
 if named and ok(p("funding")){sec([Funding]);p("funding")}
 for (k,l) in (("ai_use",[Declaration of AI use in an article]),("competing_interests",[Competing Interests])){
  let x=if named{p(k)}else{p(k+"_blind")}
  if ok(x){sec(l);x}
 }
 let bib=slots.at("bib_entries",default:())
 let manual=slots.at("bib_manual",default:none)
 if bib.len()>0 or ok(manual){
  sec([REFERENCES])
  set text(size:11pt,top-edge:11pt)
  if ok(manual){manual}
  let display=bib.enumerate().map(((i,e))=>{e.insert("label",str(i+1)+".");e})
  if display.len()>0{oni-bib-default(mode:"grid",entries:display,hanging-indent:18pt,leading:1.65pt,entry-spacing:1.65pt)}
 }
 if ok(s("appendix")){sec([APPENDIX]);s("appendix")}
}
