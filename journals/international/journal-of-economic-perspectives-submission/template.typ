#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("output_part",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:13.8pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:18pt,below:10pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:7pt)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:5pt)
  show table:set text(size:11pt)
  show table.cell:set par(leading:7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:6pt,first-line-indent:0pt)
  let section(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  let contacts=authors.map(a=>{
    let org=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup().join("; ")
    let email=a.at("email",default:"")
    let orcid=a.at("orcid",default:"")
    [#a.name#if has(org){[: #org]}#if has(email){[; #email]}#if has(orcid){[; ORCID: #orcid]}]
  }).join(parbreak())
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let print-bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:13.8pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let is-h1(x)=x.func()==heading and x.depth==1
    let i=0
    let c=counter("jep-appendix")
    counter(heading).update(0)
    c.update(0)
    {
      set heading(numbering:none)
      show heading.where(level:1):set heading(numbering:"A",supplement:[Appendix])
      show heading.where(level:1): h=>context{
        let lab=numbering("A",c.get().first())
        block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #lab#if h.body!=[Appendix]{[. #h.body]}]))
      }
      set figure(numbering:n=>numbering("A1",c.get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A1",c.get().first(),n))])
      if not nodes.any(is-h1){
        c.update(1)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        heading(level:1)[Appendix]
      }
      for x in nodes{
        if is-h1(x){
          i+=1
          c.update(i)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        x
      }
    }
  }
  let note=(contacts,s("author-note"),s("acknowledgements"),s("funding"),s("author-contributions"),s("competing-interests")).filter(has).join(parbreak())
  if mode=="supplement"{
    title()
    heading(numbering:none)[Supplementary material]
    if has(s("supplement")){s("supplement")}
    print-bib()
    return
  }
  if mode=="disclosure"{
    title()
    if named{
      contacts
      section("competing-interests",[Disclosure statement])
      section("ethics",[IRB approval])
      section("funding",[Funding])
      section("trial-registration",[Trial registration])
    }
    return
  }
  title()
  if authors.len()>0{
    block(width:100%,below:10pt,[
      #authors.map(a=>a.name).join(", ")
      #if has(note){footnote(note,numbering:n=>"*")}
    ])
    if has(note){counter(footnote).update(0)}
  }
  if named and authors.len()==0 and has(note){block(width:100%,below:12pt,text(size:11pt,note))}
  if has(s("abstract")){section("abstract",[Abstract])}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if mode=="proposal"{heading(numbering:none)[Article proposal]}
  if has(s("body")){s("body")}
  section("tables",[Tables])
  section("figures",[Figures])
  appendix()
  if named{section("ethics",[Ethics approval]);section("trial-registration",[Trial registration])}
  section("ai-declaration",[AI disclosure])
  section("data-availability",[Data and code availability])
  print-bib()
  if has(s("supplement")){
    if mode=="complete"{section("supplement",[Supplementary material])}
    else{block([Supplementary material is supplied in a separate file.])}
  }
}
