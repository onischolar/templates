#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let part=p("manuscript_part")
 let named = not meta.is_blind and ((part!="manuscript") or part in ("manuscript",))
 let authors=if named{meta.authors}else{()}
 let T(c,z:12pt,w:"regular",sty:"normal")=text(c,font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let wrap(v)=v.replace(regex("[@._+/-]"),u=>u.text+str(sym.zws))
 let mail(v)=link("mailto:"+v,wrap(v))
 let orcid(v)={
   let u=if v.starts-with("https://orcid.org/"){v}else if v.starts-with("http://orcid.org/"){"https://"+v.slice(7)}else{"https://orcid.org/"+v}
   if u.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9Xx]$"))!=none{link(u,wrap(u))}
 }
 let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(units).flatten()
 let keys=all.map(u=>u.name).dedup()
 let addr(k)={let u=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(leading:15.6pt,spacing:15.6pt,justify:false)
 let title()=B(align(center,T(meta.title,w:"bold")),below:15.6pt,sticky:true)
 let back(c)=B(T(c,w:"bold"),above:15.6pt,below:15.6pt,sticky:true)
 let info()={
   back([Author Information])
   for a in authors{
     let ids=units(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
     let e=a.at("email",default:"")
     let o=a.at("orcid",default:"")
     B([#strong[#a.name]#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){[ (corresponding author)]}#if ok(e){linebreak();[Email: #mail(e)]}#if ok(o){linebreak();[ORCID: #orcid(o)]}],below:15.6pt)
   }
   for (i,k) in keys.enumerate(){B([#super(str(i+1)) #addr(k)],below:15.6pt)}
   if ok(p("author_note")){B(p("author_note"),below:15.6pt)}
 }
 let disclosures(blind:false)={
    for (k,c) in (("funding",[Funding Statement]),("ethics",[Ethics Statement]),("ai_use",[Disclosure of AI Use]),("conflict",[Conflict of Interest])){
      let v=p(if blind{"blind_"+k}else{k})
      if ok(v){back(c);B(v)}
    }
    if not blind and ok(s("declaration")){back([Declarations]);s("declaration")}
 }
 if part=="authors"{
   title()
   if named{
     info()
     if ok(s("acknowledgements")){back([Acknowledgements]);s("acknowledgements")}
     disclosures()
   }
 }else{
   title()
   let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
   let front=ok(s("abstract")) or kw.len()>0 or ok(p("contribution"))
   if ok(s("abstract")){back([Abstract]);s("abstract")}
   if kw.len()>0{B([#emph[Keywords:] #kw.join(", ")],above:15.6pt)}
   if ok(p("contribution")){back([Contribution/Originality]);B(p("contribution"))}
   if named and authors.len()>0{
     pagebreak(weak:true)
     title()
     info()
   }
   if ok(s("body")) and (front or authors.len()>0){pagebreak(weak:true)}
   set heading(numbering:none)
   show heading:it=>{
     if it.level in (4,5) {
       let end=if it.body.fields().at("text",default:"").ends-with("."){it.body}else{[#it.body.]}
       T(end,w:"bold",sty:if it.level==5{"italic"}else{"normal"})
       text(weight:"regular")[ ]
     }else{
       B(T(it.body,w:if it.level<=2{"bold"}else{"regular"},sty:if it.level>1{"italic"}else{"normal"}),above:15.6pt,below:8pt,sticky:true)
     }
   }
   show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
   show figure.where(kind:image):set figure(supplement:[Figure])
   show figure.where(kind:table):set figure(supplement:[Table])
   show figure.where(kind:image):set figure.caption(position:bottom)
   show figure.where(kind:table):set figure.caption(position:top)
   show figure.where(kind:table):set align(left)
   show figure.where(kind:table):set text(size:10pt,top-edge:10pt)
   show figure.where(kind:table):set par(leading:1.5pt,spacing:1.5pt)
   show figure.where(kind:table):set block(breakable:false)
   show figure:set block(above:12pt,below:12pt)
   show figure.caption:it=>context{
      let n=if it.numbering==none{[]}else{[#strong[#it.supplement #numbering(it.numbering,..it.counter.at(it.location()))]#linebreak()]}
      let v=n+emph(it.body)
      if it.kind==table{block(sticky:true,T(v,z:10pt))}else{align(center,T(v))}
   }
   set figure(gap:6pt)
   set table(inset:4pt,align:center,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt,left:none,right:none)}else{none})
   show table:it=>block(width:auto,inset:0pt,stroke:(bottom:.5pt),it)
   set footnote(numbering:"1")
   show footnote.entry:set text(size:10pt,top-edge:10pt)
   if ok(s("body")){{set par(first-line-indent:(amount:1em,all:true));oni-run-in-headings(s("body"))}}
   if named{
      if ok(s("acknowledgements")){back([Acknowledgements]);s("acknowledgements")}
      disclosures()
   }else{disclosures(blind:true)}
   let bib=slots.at("bib_entries",default:())
   if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      back([References])
      {render-bib((slots.at("bib_manual", default: none)),hanging-indent:18pt,leading:15.6pt,entry-spacing:0pt);if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:18pt,leading:15.6pt,entry-spacing:0pt)}}
   }
   if ok(s("appendix")){pagebreak(weak:true);back([Appendix]);set par(first-line-indent:(amount:1em,all:true));oni-run-in-headings(s("appendix"))}
 }
}
