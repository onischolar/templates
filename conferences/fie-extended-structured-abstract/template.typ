#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let portal=meta.at("export_mode",default:"structured")=="portal"
  let category=meta.at("paper_category",default:"research")
  let wip=meta.at("paper_track",default:"full")=="wip"
  let title=if has(meta.title) and wip and not meta.title.starts-with("WIP:"){[WIP: #meta.title]}else{meta.title}
  let authors=if meta.is_blind {()} else {meta.authors}
  set document(title:if has(title){title}else{none},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:2.55pt,spacing:14.55pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:13.55pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  if portal {s("abstract");return}
  if has(title){block(width:100%,below:16.4pt,align(center,text(size:12pt,weight:"bold",title)))}
  if authors.len()>0 {
    block(width:100%,below:5pt,align(center,authors.map(a=>a.name).join(", ")))
    let orgs=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().dedup()
    if orgs.len()>0 {block(width:100%,below:12pt,align(center,orgs.join("; ")))}
  }
  if has(s("abstract")){block(width:100%,above:4pt,below:4pt,text(style:"italic")[The short EDAS abstract is separate from this structured PDF. Select EDAS abstract preview to inspect it.])}
  let items=if category=="innovative"{
    (("abstract-background",[Background]),("abstract-practice",[Practice]),("abstract-literature",[Connection to Literature]),("abstract-evaluation",[Evaluation]),("abstract-implications",[Implications]))
  }else if category=="transfer"{
    (("abstract-background",[Background]),("abstract-research-to-practice",[Research-to-Practice]),("abstract-assessment",[Method of Assessment]),("abstract-findings",[Findings]),("abstract-implications",[Implications]))
  }else{
    (("abstract-background",[Background]),("abstract-purpose",[Purpose/Research Questions]),("abstract-methods",[Methods]),("abstract-findings",[Findings]),("abstract-implications",[Implications]))
  }
  let all=(("abstract-background",[Background]),("abstract-practice",[Practice]),("abstract-literature",[Connection to Literature]),("abstract-evaluation",[Evaluation]),("abstract-research-to-practice",[Research-to-Practice]),("abstract-assessment",[Method of Assessment]),("abstract-findings",[Findings]),("abstract-purpose",[Purpose/Research Questions]),("abstract-methods",[Methods]),("abstract-implications",[Implications]))
  for (k,label) in items {
    block(width:100%,below:14.55pt,[#strong(label+[:]) #s(k)])
  }
  if has(s("body")){s("body")}
  for (k,label) in all.filter(x=>not items.map(y=>y.first()).contains(x.first())){
    if has(s(k)){block(width:100%,above:6pt,text(style:"italic",[Additional field for another abstract category: #label]));s(k)}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:12pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.55pt,entry-spacing:2.55pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    heading[Appendix]
    block[The structured abstract must be submitted in the required 300–400 words. This extra appendix is included here for checking; remove it before submission.]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}
