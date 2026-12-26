
#import "/__oni__/bib.typ": render-bib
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
 let named=not meta.is_blind
 let aa=if named{meta.authors}else{()}
 let get(k)=slots.at(k,default:none)
 let field(k,d:"")=meta.at(k,default:d)
 let yes(x)=x!=none and x!="" and x!=[]
 let use(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let all=aa.map(use).flatten()
 let own(a)=use(a).map(u=>u.name).dedup()
 let units=all.map(u=>u.name).dedup()
 let org(k)={
  let u=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if u==none{k}else{u.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 set document(title:meta.title,author:aa.map(a=>a.name))
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:35.4pt,all:false),leading:1.55pt,spacing:1.55pt,justify:true)
 let f(x,s:10pt)=text(size:s,top-edge:s,bottom-edge:0pt,x)
 let p(x,a:0pt,z:0pt,k:false)=block(width:100%,above:a,below:z,sticky:k,x)
 let rr(s:0.5pt)=line(length:100%,stroke:s)
 let two-lines()=stack(dir:ttb,spacing:1pt,rr(),rr())
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let journal=if field("journal")=="edulearn"{"Journal of Education and Learning (EduLearn)"}else{"International Journal of Evaluation and Research in Education (IJERE)"}
 let abbr=if field("journal")=="edulearn"{"J Edu & Learn"}else{"Int J Eval & Res Educ"}
 let issn=if field("journal")=="edulearn"{"2089-9823"}else{"2252-8822"}
 let home=if field("journal")=="edulearn"{"https://edulearn.intelektual.org"}else{"https://ijere.iaescore.com"}
 set page(paper:"a4",margin:(left:85.05pt,right:70.9pt,top:70.9pt,bottom:70.9pt),header-ascent:4.8pt,footer-descent:2pt,
  header:context {
   set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt)
   let pg=counter(page).get().first()
   if pg==1{
    move(dy:11.6pt,p(f(strong(journal))))
    move(dy:23.1pt,grid(columns:(1fr,45pt),f("ISSN: "+issn),align(right,text(str(pg)))))
   }else{
    grid(columns:(25pt,1fr,106pt),text(str(pg)),align(center,abbr),align(right,"ISSN: "+issn))
   }
  },
  footer:context {
   set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt)
   if counter(page).get().first()==1{p(emph([#strong[Journal homepage:] #home]))}
  })
 {
  set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
  v(31pt)
  p(align(center,f(strong(meta.title),s:16pt)),k:true)
  if aa.len()>0{
   v(25.9pt)
   p(align(center,strong(aa.map(a=>{
    let k=own(a).map(q=>str(units.position(n=>n==q)+1)).join(",")
    [#a.name#if k!=""{super(k)}]
   }).join([, ]))))
   for (i,k) in units.enumerate(){
    if i>0{v(1.2pt)}
    p(align(center,f([#super(str(i+1))#org(k)],s:8pt)))
   }
  }
  if yes(get("abstract")) or kw.len()>0{
   v(23.05pt)
   let left=block(width:100%,{
    p(strong[Article Info],k:true)
    if kw.len()>0{
     v(12pt)
     p(emph(strong[Keywords:]),k:true)
     for k in kw{p(k)}
    }
   })
   let right=block(width:100%,{
    if yes(get("abstract")){
     p(strong[ABSTRACT],k:true)
     rr()
     v(8.1pt)
     p({set text(size:9pt,top-edge:9pt,bottom-edge:0pt);set par(leading:1.35pt,spacing:1.35pt,justify:true);get("abstract")})
     v(6pt)
     rr()
    }
    for a in aa.filter(a=>a.at("corresponding",default:false)==true and yes(a.at("email",default:""))){
     v(8pt)
     p(f([Corresponding Author: #a.name; #mail(a.email)],s:9pt))
    }
   })
   two-lines()
   v(3.15pt)
   grid(columns:(145.5pt,1fr),column-gutter:8pt,inset:(x:4pt),left,right)
   v(9pt)
   two-lines()
  }
 }
 let hd(x)=p(align(left,strong(x)),a:12pt,z:4pt,k:true)
 set heading(numbering:(..n)=>n.pos().map(str).join(".")+".")
 show heading:it=>context{
  let t=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(3pt)]}
  hd(t+(if it.level==1{upper(it.body)}else{it.body}))
 }
 set figure(gap:6pt)
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>p(align(center,[#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body]),k:it.kind==table)
 set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:2pt)
 show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
 show table:set text(size:8pt,top-edge:8pt)
 show table:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
 show figure.where(kind:table):f=>context {
   if f.placement==none and measure(f.body,width:300pt).height>210pt{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       {show block:set block(breakable:true);f.body}
     })
   }else{f}
 }
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[#numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let complete=yes(get("abstract"))
 let note(label,k,req:false)={let q=field(k);if yes(q) or req{hd(label);if yes(q){q}}}
 slots.body
 if named and yes(get("acknowledgements")){hd([ACKNOWLEDGMENTS]);get("acknowledgements")}
 if complete or named and yes(get("funding")) or not named and yes(field("blind_funding")){
  hd([FUNDING INFORMATION])
  if named and yes(get("funding")){get("funding")}
  if not named and yes(field("blind_funding")){field("blind_funding")}
 }
 note([AUTHOR CONTRIBUTIONS STATEMENT],if named{"contributions"}else{"blind_contributions"},req:complete)
 note([CONFLICT OF INTEREST STATEMENT],if named{"conflicts"}else{"blind_conflicts"},req:complete)
 note([INFORMED CONSENT],if named{"consent"}else{"blind_consent"})
 note([ETHICAL APPROVAL],if named{"ethics"}else{"blind_ethics"})
 note([DATA AVAILABILITY],if named{"data_availability"}else{"blind_data_availability"},req:complete)
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  hd([REFERENCES])
  set text(size:8pt,top-edge:8pt)
  ({render-bib(slots.at("bib_manual", default: none), leading:1.2pt, entry-spacing:1.2pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.2pt,entry-spacing:1.2pt)}})
 }
 if named and aa.len()>0 and complete{
  hd([BIOGRAPHIES OF AUTHORS])
  for a in aa{
   let o=a.at("orcid",default:"")
   let em=a.at("email",default:"")
   p(f([#strong(a.name)#if yes(em){[ #mail(em)]}#if yes(o){[ #link(if o.starts-with("http"){o}else{"https://orcid.org/"+o},o)]}],s:9pt))
  }
  if yes(field("biographies")){p(f(field("biographies"),s:9pt))}
 }
 if yes(get("appendix")){
  if field("appendix_kind")=="biographies"{
   if named{get("appendix")}
  }else{
   if get("appendix_labels_provided")!=true{hd([APPENDIX])}
   get("appendix")
  }
 }
}
