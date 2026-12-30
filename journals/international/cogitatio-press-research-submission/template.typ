#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:42.55pt,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let journal=("media-and-communication":"Media and Communication","politics-and-governance":"Politics and Governance","social-inclusion":"Social Inclusion","urban-planning":"Urban Planning","ocean-and-society":"Ocean and Society").at(g("journal"),default:"")
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),
    header-ascent:16.4%,header:pdf.artifact(image("assets/cogitatio.png",width:27mm)),
    footer-descent:38%,footer:context{
      if counter(page).get().first()>1{
        set text(size:9pt)
        set par(justify:false)
        set par.line(numbering:none)
        grid(columns:(1fr,auto),journal,str(counter(page).get().first()))
      }
    })
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2.45pt,spacing:14.45pt,justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:13pt) if g("line_numbers",d:true) and mode in ("manuscript","complete")
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(width:100%,above:14.45pt,below:14.45pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(numbering:none):set text(weight:"bold",style:"normal")
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):f=>context{
    let nc=counter("cog-table-note")
    nc.update(0)
    {
      show footnote:n=>context{
        nc.step()
        context{let j=nc.get().first();[#metadata((owner:f.location(),index:j,body:n.body))<cog-table-note>#super(numbering("a",j))]}
      }
      f
    }
    let notes=query(<cog-table-note>).map(m=>m.value).filter(m=>m.owner==f.location())
    if notes.len()>0{
      block(width:100%,align(left,[Notes: #notes.map(n=>[#super(numbering("a",n.index)) #n.body]).join("; ")]))
    }
  }
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering). ])}#c.body
  ]))
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2.45pt,spacing:2.45pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  show footnote:f=>[ (#emph[Note:] #f.body)]
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,{
    set text(size:18pt,weight:"bold")
    set par(justify:false,leading:4pt,spacing:16pt)
    meta.title
  })}
  let sect(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let paired(keys,safe)={
    let v=(if named{keys}else{safe}).map(s).filter(has)
    if named and v.len()==0{v=safe.map(s).filter(has)}
    v.join(parbreak())
  }
  let fields(t,ks)={
    let v=ks.map(s).filter(has)
    if v.len()>0{heading(numbering:none,t);v.join(parbreak())}
  }
  let foot-reject(k)=if has(s(k)){
    block(width:100%,[This journal does not include #k in the submission; the supplied content is retained in the complete checking copy.])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.45pt,entry-spacing:14.45pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    heading(numbering:none)[Authors and Affiliations]
    block(authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", "))
    for (i,a) in authors.enumerate(){
      let af=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      let detail=(af.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")).filter(has)
      block([#(i+1). #detail.join("; ")])
      if has(a.at("present_address",default:"")){block([Present address: #a.name, #a.present_address])}
      if a.at("corresponding",default:false){block([Correspondence: #a.name #if has(a.at("email",default:"")){[(#a.email)]}])}
    }
    fields([Contact details],("contact-details","correspondence"))
    sect("Present address details","present-address")
    fields([Author contributions],("author-contributions","credit"))
    sect("Author note","author-note")
    sect("Author biographies","author-biography")
  }
  let ai()={
    let v=paired(("ai-declaration",),("anonymous-ai-declaration","ai-declaration-blind"))
    heading(numbering:none)[AI Disclosure]
    if has(v){v}
    else if g("ai_status")=="none"{[The authors declare that no AI tools were used in the research, writing, or editing of this manuscript.]}
    else{[AI disclosure not provided.]}
  }
  let method-add()={
    let v=paired(("ai-methods",),("ai-methods-blind",))
    if has(v){heading(level:2)[AI Use in Methods];v}
  }
  let main()={
    let b=s("body")
    let material=if b==none{()}else if b.has("children"){b.children}else{(b,)}
    let m=material.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)).contains("method"))
    let next=if m!=none{material.slice(m+1).position(x=>x.func()==heading and x.depth==1)}else{none}
    let end=if m!=none and next!=none{m+1+next}else{material.len()}
    if has(s("introduction")){heading[Introduction];s("introduction")}
    material.slice(0,end).join()
    if has(s("methods")){heading[Methods];s("methods")}
    method-add()
    material.slice(end).join()
    for (label,k) in (("Results","results"),("Discussion","discussion")){if has(s(k)){heading(label);s(k)}}
    let v=("conclusion","conclusions").map(s).filter(has)
    if v.len()>0{heading[Conclusion];v.join(parbreak())}
    s("tables");s("figures")
    sect("Figure legends","figure-legends")
  }
  let appendix()=if has(s("appendix")){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14.45pt,below:14.45pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let supplements()=fields([Supplementary material],("supplement","supplementary","supplementary-caption"))
  if mode=="supplement"{title();supplements();if ("supplement","supplementary").any(k=>has(s(k))){refs()}}
  else{
    if has(journal){block(width:100%,align(right,strong(journal)))}
    block(g("article_type",d:"Article"))
    title()
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{
      heading(numbering:none)[Keywords]
      meta.keywords_list.sorted(key:lower).join("; ")
    }
    main()
    if named{fields([Acknowledgments],("acknowledgements","credits"))}
    for (t,pr,bl) in (("Funding",("funding",),("funding-blind",)),("Conflict of Interests",("conflicts","conflict-of-interest","competing-interests"),("conflict-of-interest-blind","competing-interests-blind")),("Data Availability",("data-availability",),("data-availability-blind",)),("Ethics",("ethics","consent-participate","consent-publication"),("ethics-blind","consent-blind"))){
      let v=paired(pr,bl)
      if has(v){heading(numbering:none,t);v}
    }
    if named{sect("Permissions","permissions")}
    refs()
    appendix()
    identity()
    ai()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if mode=="complete"{
      if has(s("notes")){sect("Notes (not part of submission)","notes")}
      if has(s("epigraph")){sect("Epigraph (not part of submission)","epigraph")}
      if ("supplement","supplementary","supplementary-caption").any(k=>has(s(k))){pagebreak(weak:true);supplements()}
    }else{
      foot-reject("notes");foot-reject("epigraph")
      if ("supplement","supplementary","supplementary-caption").any(k=>has(s(k))){block([Supplementary material is supplied separately for online publication.])}
    }
  }
}
