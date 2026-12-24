#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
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
 let cm=latin-serif
 let T(c,z:10pt,w:"regular",style:"normal",track:0pt)=text(c,font:cm,size:z,weight:w,style:style,tracking:track,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let short=p("short_title")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(width:172mm,height:245mm,margin:(left:19.4mm,right:18.6mm,top:28.4mm,bottom:72pt),
  header-ascent:24.91pt,header:context{
   let pg=counter(page).get().first()
   let n=T(str(pg))
   set par(leading:2pt,spacing:2pt,justify:false)
   if pg==1{
    move(dy:11.81pt,block(width:100%,stroke:(bottom:.4pt),inset:(bottom:.88pt),
     T([KYBERNETIKA — MANUSCRIPT PREVIEW],z:8pt,track:1.8pt)))
   }else if calc.even(pg){
    let brief=if named{
     let supplied=p("short_authors")
     if ok(supplied){supplied}else{authors.map(a=>a.name).join(", ")}
    }else{[]}
    grid(columns:(auto,1fr),n,align(right,move(dy:1pt,T(upper(brief),z:8pt))),column-gutter:8.5pt,align:horizon)
   }else{
    let brief=if ok(short){short}else{meta.title}
    grid(columns:(1fr,auto),move(dy:1pt,T(brief,z:8pt,style:"italic")),n,column-gutter:8.5pt,align:horizon)
   }
  })
 set text(font:cm,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
 set par(leading:2pt,spacing:2pt,justify:true)
 v(28.62pt)
 B({set par(leading:2pt,spacing:2pt,justify:false);T(upper(meta.title),z:12pt,w:"bold")},below:24.62pt,sticky:true)
 if authors.len()>0{
  B(align(left,[#h(12.75pt)#smallcaps(authors.map(a=>a.name).join(", ",last:" and "))]),below:67.16pt)
 }else{v(15.5pt)}
 if ok(s("abstract")){
  set text(size:9pt,top-edge:9pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:(amount:12.75pt,all:true))
  s("abstract")
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{B(T([#emph([Keywords:]) #h(8pt)#kw.join(", ")],z:9pt),above:9.5pt)}
 if ok(p("msc")){B(T([#emph([Classification:]) #h(8pt)#p("msc")],z:9pt),above:8.66pt)}
 let sec(c,z:10pt)=B([#h(8.5pt)#T(c,z:z)],above:13.14pt,below:8.43pt,sticky:true)
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(3.4pt)]}
  let c=if it.level==1{upper(it.body)}else{it.body}
  B([#h(8.5pt)#T(n+c,w:if it.level==2{"bold"}else{"regular"})],above:13.14pt,below:8.43pt,sticky:true)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). ]}
  align(center,T(n+it.body,z:9pt,w:"bold"))
 }
 set figure(gap:13pt)
 show table:set text(size:9pt,top-edge:9pt)
 set table(inset:3pt,stroke:.45pt)
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){
  set par(first-line-indent:(amount:12.75pt,all:false))
  s("body")
 }
 if named and ok(s("acknowledgements")){sec([ACKNOWLEDGEMENT]);s("acknowledgements")}
 if ok(s("appendix")){sec([APPENDIX]);s("appendix")}
 let bib=slots.at("bib_entries",default:())
 let manual=slots.at("bib_manual",default:none)
 if bib.len()>0 or ok(manual){
  B([#h(8.5pt)#T([REFERENCES],z:9pt,track:1.8pt)],above:13.14pt,below:4.6pt,sticky:true)
  line(length:100%,stroke:.4pt)
  block(inset:(left:9.22pt),above:7.8pt,{
   set text(size:9pt,top-edge:9pt)
   manual
   if bib.len()>0 {
    oni-bib-default(mode:"grid",entries:bib,hanging-indent:14.71pt,leading:2pt,entry-spacing:3.99pt)
   }
  })
 }
 if authors.len()>0{
  let hasaddr(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  for a in authors{
   let us=hasaddr(a)
   let addr=us.map(u=>if ok(u.at("name_en",default:"")){u.name_en}else{u.name}).dedup()
   B(T([#strong(a.name)#if addr.len()>0{[, #addr.join("; ")]}],style:"italic"),above:20.46pt,below:2pt,sticky:ok(a.at("email",default:"")))
   if ok(a.at("email",default:"")){B([#h(12.75pt)#T([e-mail: #mail(a.email)],style:"italic")])}
  }
 }
}
