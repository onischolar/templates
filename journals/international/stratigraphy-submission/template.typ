#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:14.3pt,spacing:20pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:25pt,below:8pt,sticky:true)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:25pt,below:8pt,strong(upper(h.body)))
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>text(weight:"regular",style:"italic",h.body+[. ])
  show footnote:f=>if mode=="main"{
    text(style:"italic",size:11pt)[ (Footnote not permitted in the submission. View the complete manuscript to review this note.)]
  }else{f}
  set footnote.entry(separator:if mode=="main"{none}else{line(length:30%,stroke:.5pt)})
  show footnote.entry:e=>if mode!="main"{e}
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:14.3pt,spacing:7pt)
  show figure.caption:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set table(align:left+top,inset:4pt)
  show:oni-figures
  let section(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let statement(t,k)=if has(safe(k)){heading(numbering:none,t);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let marked=people.filter(x=>x.at("corresponding",default:false))
  let corresponding(a)=a in marked or (marked.len()==0 and people.len()>0 and a==people.first())
  let front()={
    if has(meta.title){
      block(width:100%,sticky:true,below:12pt,text(size:14pt,weight:"bold",meta.title))
    }
    if has(g("running_title")){block([Short title: #g("running_title")])}
    if named{
      if people.len()>0{
        block(width:100%,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", "))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in people{
          let details=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
          if details.len()>0 or corresponding(a){
            block([#a.name#if corresponding(a){[ (Corresponding author)]}#if details.len()>0{[: #details.join("; ")]}])
          }
          if has(a.at("present_address",default:"")){block([#a.name: #a.present_address])}
          if has(a.at("note",default:"")){block([#a.name: #a.note])}
        }
      }
      section([Contact details],"contact-details")
      section([Author note],"author-note")
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:7pt)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let ap=s("appendix")
    let parts=ap.at("children",default:(ap,))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:25pt,below:8pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        if starts.len()==0{heading(level:1,[Appendix])}
        parts.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:parts.len())).join()
      }
    }
  }
  if mode=="title"{front();return}
  if mode=="cover"{
    heading(numbering:none)[Cover letter]
    if named{
      s("cover-letter")
      for a in people.filter(corresponding){block([Corresponding author: #a.name])}
    }
    return
  }
  if mode=="supplement"{section([Supplementary material],"supplementary");refs();return}
  front()
  section([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  if available("body"){oni-run-in-headings(s("body"),levels:(4,))}
  s("tables")
  s("figures")
  if available("notes"){
    if mode=="main"{block([Additional notes are not permitted in the submission. View the complete manuscript to review them.])}
    else{section([Additional notes],"notes")}
  }
  statement([Competing interests],"competing-interests")
  statement([Data availability],"data-availability")
  statement([Author contributions],"author-contributions")
  statement([AI declaration],"ai-declaration")
  statement([Funding],"funding")
  if named{section([Acknowledgments],"acknowledgements")}
  appendix()
  refs()
  if mode=="complete"{
    if available("supplementary"){pagebreak(weak:true);section([Supplementary material],"supplementary")}
    if named and available("cover-letter"){pagebreak(weak:true);section([Cover letter],"cover-letter")}
  }else{
    if available("supplementary"){block([Supplementary material accompanies the manuscript separately. Use the supplementary-material export to include it.])}
    if named and available("cover-letter"){block([The cover letter accompanies the manuscript separately.])}
  }
}
