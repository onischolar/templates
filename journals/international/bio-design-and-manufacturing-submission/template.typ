#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let small-size=11pt
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:72pt,right:72pt),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:true,first-line-indent:(amount:0pt,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:10pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ #h(.5em)])
  show figure.caption:set text(size:small-size)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(kind:table):set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:small-size)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  let title-page()=if named{
    set page(margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),numbering:none)
    set par(leading:3pt,spacing:5pt,justify:false,first-line-indent:0pt)
    align(center,text(size:18pt,weight:"bold",[Title Page]))
    heading(numbering:none)[Manuscript title]
    meta.title
    heading(numbering:none)[All authors’ full names]
    authors.map(a=>a.name).join(", ")
    heading(numbering:none)[Affiliations]
    for a in authors{
      let u=units(a)
      if u.len()>0{block([#a.name: #u.join("; ")])}
      for (k,l) in (("address","Address"),("present_address","Present address"),("orcid","ORCID"),("note","Note")){
        let v=a.at(k,default:"")
        if has(v) and v not in u{block([#a.name — #l: #v])}
      }
    }
    heading(numbering:none)[Corresponding-author information/email]
    for a in authors{
      if has(a.at("email",default:"")){block([#a.name#if a.at("corresponding",default:false){super("*")}: #a.email])}
    }
    section("title-note",[Title Note])
    section("author-note",[Author Note])
    section("contact-details",[Contact Details])
    heading(numbering:none)[Funding/Acknowledgements]
    if has(s("funding")){s("funding")}
    if has(s("acknowledgements")){s("acknowledgements")}
    heading(numbering:none)[Author contributions]
    if has(s("author-contributions")){s("author-contributions")}
    section("competing-interests",[Conflict of interest])
    section("ethics-approval",[Ethics approval])
    section("data-availability",[Data availability])
    section("ai-declaration",[AI disclosure])
    pagebreak(weak:true)
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt,justify:false)
    align(center,text(size:18pt,weight:"bold",[Disclosure Form]))
    let answer(k,opts)={
      let v=g("disclosure_"+k)
      let chosen=if has(v){v.split(regex("[ \\t]*;[ \\t]*"))}else{()}
      for (i,o) in opts.enumerate(){
        if i>0{[  ]}
        [#if chosen.any(x=>x==o or x.starts-with(o+" (")){[☑]}else{[☐]} #o]
      }
      if has(v) and chosen.any(x=>x not in opts){parbreak();v}
    }
    let rows=(
      ("conflict",[Conflict of interest],("Yes","No","Other")),
      ("ethics",[Ethics committee approval declared in manuscript],("Yes","No","Not applicable")),
      ("trial",[Clinical trial registered before first participant enrollment],("Yes","No","Not applicable")),
      ("data",[Availability of original research data],("In manuscript","Supplement","On request","Repository","Other")),
      ("ai_research",[AI used for conducting research],("No","Coding","Data analysis","Literature search","Other")),
      ("ai_text",[AI used in drafting abstract or main text],("No","Yes")),
      ("ai_references",[AI used in drafting reference list],("No","Yes (all references verified)")),
      ("ai_figures",[AI used to generate or edit figures],("No","Yes")),
      ("ai_tables",[AI used to generate or edit tables],("No","Yes")),
      ("ai_formatting",[AI used to format manuscript],("No","Yes")),
      ("ai_language",[AI used for language polishing],("No","Yes (proofread)")),
    )
    table(columns:(48%,52%),stroke:.5pt,inset:4pt,table.header([*Question*],[*Answer*]),..rows.map(((k,label,opts))=>(label,answer(k,opts))).flatten())
    block(above:8pt,[On behalf of all authors, the corresponding author confirms and accepts responsibility for the disclosed information concerning conflicts, ethics, clinical registration, data availability, and AI usage.])
    block(above:8pt,[Corresponding author’s signature: #box(width:40mm,stroke:(bottom:.45pt),height:1em)])
  }
  if mode=="title-page"{title-page();return}
  if mode=="supplement"{
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  if mode=="preview" and named{title-page();pagebreak(weak:true)}
  if mode=="revision" and has(s("revision-response")){section("revision-response",[Response to Reviewers]);pagebreak(weak:true)}
  if has(meta.title){block(width:100%,below:15.6pt,text(size:15pt,weight:"bold",meta.title))}
  if named and mode!="preview"{
    block(authors.map(a=>a.name).join(", "))
    for a in authors{
      let u=units(a)
      if u.len()>0{block([#a.name: #u.join("; ")])}
      for v in (a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")){if has(v){block(v)}}
    }
  }
  let short=g("article_type",d:"research")=="short" and mode!="preview"
  if has(s("abstract")){
    if short{notice([Short papers do not include an abstract; retained in the complete proof.])}
    else{heading(numbering:none)[Abstract];s("abstract")}
  }
  if meta.keywords_list.len()>0{
    if short{notice([Short papers do not include keywords; retained in the complete proof.])}
    else{block([*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  slots.at("body",default:[])
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:8pt,below:3pt,sticky:true,[
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){[. ];h.body}
        ])
      }
      if majors.len()==0{block(width:100%,above:8pt,below:3pt,sticky:true,[Appendix])}
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{
          groups.push(current)
          current=()
        }
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let number=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{number+=1}
        let letter=numbering("A",calc.max(1,number))
        counter(math.equation).update(0)
        {
          set math.equation(numbering:i=>[(#letter#i)])
          group.join()
        }
      }
    }
  }
  if named and mode!="preview"{
    for (k,l) in (("acknowledgements","Acknowledgements"),("funding","Funding"),("author-contributions","Author contributions"),("competing-interests","Conflict of interest"),("ethics-approval","Ethics approval"),("data-availability","Data availability"),("ai-declaration","AI disclosure"),("title-note","Title Note"),("author-note","Author Note"),("contact-details","Contact Details")){
      section(k,text(l))
    }
  }
  if named and mode!="preview" and ("conflict","ethics","trial","data","ai_research","ai_text","ai_references","ai_figures","ai_tables","ai_formatting","ai_language").any(k=>has(g("disclosure_"+k))){notice([Disclosure form is included with the named title page.])}
  refs()
  section("graphical-abstract",[Graphical Abstract])
  if has(s("supplementary")){
    if mode=="preview"{section("supplementary",[Supplementary Material])}
    else{notice([Supplementary material is supplied separately.])}
  }
  if mode!="revision" and has(s("revision-response")){
    if mode=="preview"{section("revision-response",[Response to Reviewers])}
    else{notice([Response to reviewers is included in the revision manuscript.])}
  }
}
