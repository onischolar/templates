#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let aa=if named {meta.authors}else{()}
 let title=meta.title
 let yes(x)=x!=none and x!="" and x!=[]
 let get(k)=slots.at(k,default:none)
 let jel=meta.at("jel",default:"")
 set document(title:title,author:aa.map(a=>a.name))
 set page(width:160mm,height:230mm,margin:(top:20mm,bottom:15mm,x:16.5mm))
 set text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
 set par(justify:true,leading:(10.5pt * 0.15),spacing:(10.5pt * 0.15),first-line-indent:(amount:10mm,all:true))
 let plain(x,above:0pt,below:0pt)=block(above:above,below:below,[
  #set par(first-line-indent:0pt)
  #x
 ])
 let af(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let own(a)=af(a).map(u=>u.name).dedup()
 let all=aa.map(af).flatten()
 let ids=aa.map(own).flatten().dedup()
 let unit(k)={
  let u=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if u==none {k}else{u.name_en}
 }
 let corresponding(a)=a.at("corresponding",default:false)
 plain([#strong(title)#if named and yes(get("funding")) {footnote(numbering:n=>"†",get("funding"))} ],below:6pt)
 if aa.len()>0 {
  let mails=aa.filter(a=>yes(a.at("email",default:"")))
  let point=aa.find(corresponding)
  let point=if point==none and aa.len()>0 {aa.first()}else{point}
  plain(aa.map(a=>{
   let nn=own(a).map(k=>str(ids.position(x=>x==k)+1)).join(",")
   [
    #a.name#if nn!="" {super(nn)}
    #if a==point {
     if mails.len()>0 {
      footnote(numbering:n=>"*",mails.map(person=>[
       #if corresponding(person) {[Corresponding author: ]}#person.name: #link("mailto:"+person.email,person.email)
      ]).join([; ]))
     }else if corresponding(a){super("*")}
    }
   ]
  }).join([, ],last:[ and ]),below:3pt)
  for (i,k) in ids.enumerate() {plain([#super(str(i+1)) #unit(k)])}
 }
 if yes(get("abstract")){plain([#strong[Summary:] #get("abstract")],above:6pt)}
 let kw=meta.at("keywords_list",default:())
 if kw.len()>0{plain([#strong[Key words:] #kw.join(", ")],above:3pt)}
 if yes(jel){plain([#strong[JEL:] #jel],above:3pt)}
 set heading(numbering:"1.1")
 show heading:it=>context {
  let no=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))+[ ]}
  block(sticky:true,plain(strong(no+it.body),above:9pt,below:3pt))
 }
 set figure.caption(position:top)
 set figure(gap:5pt)
 show figure.caption:it=>block(sticky:it.kind == table,width:100%,align(left,[
  #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}]) #it.body
 ]))
 set table(stroke:.4pt,inset:4pt)
 show table:set par(first-line-indent:0pt,leading:(10.5pt * 0.15),spacing:(10.5pt * 0.15))
 show footnote.entry:set par(first-line-indent:0pt)
 counter(footnote).update(0)
 slots.body
 if named and yes(get("acknowledgements")){
  plain(strong[Acknowledgements],above:9pt,below:3pt)
  get("acknowledgements")
 }
 if slots.at("bibliography",default:none) not in (none,[]){
  pagebreak(weak:true)
  plain(strong[References],below:4pt)
  set par(first-line-indent:0pt)
  { {set par(first-line-indent:0pt,hanging-indent:18pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",hanging-indent:18pt,entries:slots.bib_entries)}}
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{plain(strong[Appendix],above:9pt)}
  get("appendix")
 }
}
