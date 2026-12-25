#import "/__oni__/bib.typ": oni-bib-default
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
  let x=all.find(u=>u.name==k and yes(u.at("name_en",default:"")))
  if x==none{k}else{x.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 let lead=if field("line_spacing",d:"single")=="one-and-a-half"{8.7pt}else{1.8pt}
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:(x:70.82pt,top:63pt,bottom:70.82pt))
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:lead,spacing:lead)
 let p(x,above:lead,below:lead,sticky:false)=block(above:above,below:below,sticky:sticky,x)
 p(strong(meta.title),sticky:true,below:7.8pt)
 if aa.len()>0{
  p(aa.map(a=>{
   let marks=own(a).map(k=>str(units.position(n=>n==k)+1))
   if a.at("corresponding",default:false){marks.push("*")}
   [#a.name#if marks.len()>0{super(marks.join(","))}]
  }).join([, ]),below:7.8pt)
  for (i,k) in units.enumerate(){p([#super(str(i+1)) #org(k)])}
  for a in aa.filter(a=>a.at("corresponding",default:false)){
   let e=a.at("email",default:"")
   if yes(e){p([\* Corresponding author’s e-mail: #link("mailto:"+e,e)])}
  }
 }
 if yes(get("abstract")){p(strong[Abstract],above:7.8pt,below:7.8pt,sticky:true);get("abstract")}
 if kw.len()>0{p([#strong[Keywords:] #kw.join(", ")],above:7.8pt)}
 set heading(numbering:none)
 show heading:it=>{
  let name=if it.level==1{strong(upper(it.body))}else if it.level==2{strong(it.body)}else{emph(it.body)}
  p(text(size:12pt,top-edge:12pt,bottom-edge:0pt,name),above:12pt,below:lead,sticky:true)
 }
 show table:set text(font:("Arial",)+latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
 set figure(gap:6pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},[
  #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}.]) #text(size:if it.kind==table{12pt}else{11.04pt},it.body)
 ]))
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else if e!=none and e.func()==figure and e.kind==image and e.numbering!=none{
   link(it.target,[Fig. #numbering(e.numbering,..e.counter.at(e.location()))])
  }else{it}
 }
 block([#set par(first-line-indent:(amount:14.16pt,all:true),justify:true);#slots.body])
 let statement(k,x)=if yes(x){p(strong(k),above:12pt,sticky:true);x}
 if named{
  statement([Acknowledgements],get("acknowledgements"))
  statement([Funding],get("funding"))
 }
 statement([Declaration of AI use in an article],field(if named{"ai_declaration"}else{"blind_ai_declaration"}))
 if slots.at("bibliography",default:none) not in (none,[]){
  p(strong[REFERENCES],above:12pt,sticky:true)
  { {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries)}}
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{p(strong[APPENDIX],above:12pt,sticky:true)}
  get("appendix")
 }
}
