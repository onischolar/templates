#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let aa=if named{meta.authors}else{()}
 let get(k)=slots.at(k,default:none)
 let field(k,d:"")=meta.at(k,default:d)
 let yes(x)=x!=none and x!="" and x!=[]
 let main=not named or field("output_mode",d:"preview")!="cover-only"
 let use(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let org(a)=use(a).map(u=>{let en=u.at("name_en",default:"");if yes(en){en}else{u.name}}).dedup()
 let kw=meta.at("keywords_list",default:())
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:1in)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
 let p(x,sticky:false)=block(above:15.6pt,below:15.6pt,sticky:sticky,x)
 let centered(x,sticky:false)=p(block(width:100%,align(center,x)),sticky:sticky)
 if named and (not main or aa.len()>0 or yes(get("acknowledgements")) or yes(field("submission_declaration"))){
  centered(meta.title,sticky:true)
  for a in aa{
   centered(a.name,sticky:true)
   for unit in org(a){centered(unit)}
   let e=a.at("email",default:"")
   if a.at("corresponding",default:false) and yes(e){
    centered([Email: #link("mailto:"+e,e)])
   }
  }
  let ack=get("acknowledgements")
  let statement=field("submission_declaration")
  if yes(ack) or yes(statement){
   v(1fr)
   if yes(statement){p(statement)}
   if yes(ack){p(ack)}
  }
  if main{pagebreak()}
 }
 if main{
  let has-body=slots.body not in (none,"",[],[ ]) or get("bibliography") not in (none,"",[],[ ]) or get("appendix") not in (none,"",[],[ ])
  let abstract=get("abstract")
  if yes(meta.title) or yes(abstract) or kw.len()>0{
   centered(meta.title,sticky:true)
   if yes(abstract){
    centered([Abstract],sticky:true)
    abstract
   }
   if kw.len()>0{p([#emph[Keywords:] #kw.join(", ")])}
   if has-body{pagebreak()}
  }
  if has-body{
  set page(footer:context{
   let hits=query(<jpss-body-start>)
   if hits.len()>0{
    let start=hits.first().location().page()
    let n=here().page()-start+1
    if n>0{align(right,str(n))}
   }
  })
  [#metadata(none)<jpss-body-start>]
  set heading(numbering:none)
  show heading:it=>block(above:29.4pt,below:15.6pt,sticky:true,text(size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold",it.body))
  show figure:set figure.caption(position:top)
  show figure.caption:it=>p(block(sticky:it.kind == table,width:100%,[
   #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}]): #it.body
  ]),sticky:true)
  {
   set par(first-line-indent:(amount:.5in,all:true))
   show heading:set par(first-line-indent:0pt)
   show figure.caption:set par(first-line-indent:0pt)
   show table:set par(first-line-indent:0pt)
   slots.body
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   centered(strong[References],sticky:true)
   manual-and-structured-bib(slots,mode:"hanging",hanging-indent:12.7mm,entries:slots.bib_entries)
  }
  if yes(get("appendix")){
   let a={
     if get("appendix_labels_provided")!=true{centered(strong[Appendix],sticky:true)}
     get("appendix")
   }
   context if measure(a,width:210mm - 2in).height < 140mm{block(breakable:false,a)}else{a}
  }
   }
 }
}
