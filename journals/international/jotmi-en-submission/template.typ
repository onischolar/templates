#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in ("",none,[])
  let mode=meta.at("output",default:"preview")
  let named = not meta.is_blind and ((mode!="manuscript") or mode in ("manuscript",))
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:if mode=="title-page"{au.map(a=>a.name)}else{()})
  let margins=(x:1.25in,y:1in)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:19pt,spacing:25pt,justify:false)
  let row(c,n:11pt,lead:3pt,above:0pt,below:0pt,sticky:false,a:left)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(size:n)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(a,c)
  })
  let pairs(k)=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).filter(p=>p.len()==2)
  let lookup(k,key)={
    let hit=pairs(k).find(p=>p.first()==key)
    if hit!=none{hit.last()}else{""}
  }
  let kw=meta.at("keywords_list",default:()).join("; ")
  let ai=g("ai_use")
  let author-note(c)=row(strong(c),n:12pt,above:10pt,below:4pt,sticky:true)
  let disclosure(c,x)=if ok(x){author-note(c);x}
  let contact(a)=if ok(a.at("email",default:"")){a.email}else{lookup("author_emails",a.name)}
  let orcid(a)=if ok(a.at("orcid",default:"")){a.orcid}else{lookup("author_orcids",a.name)}
  let unit(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
  if named{
    page(paper:"us-letter",margin:margins,header-ascent:24.25pt,header:row([This file is for internal use only and must not be shared with reviewers or section editors.],n:11pt),{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:3.8pt,spacing:10pt,justify:false)
      v(24.95pt)
      row(strong([Title Page Template]),n:14pt,a:center,below:36.6pt,sticky:true)
      row(strong([Title of the Article:]),n:12pt,below:16.8pt,sticky:true)
      row(meta.title,n:12pt,below:9pt)
      author-note([Author Details])
      set table(stroke:.45pt+black,align:left+top,inset:(x:4pt,y:4pt))
      show table.cell:set text(size:10pt)
      show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      let cols(xs)=xs.map(x=>strong(x))
      if au.len()>0{
        align(left,block(width:367.3pt,breakable:true,table(columns:(51.7pt,66.1pt,70.4pt,117.2pt,61.9pt),table.header(..cols(("#", [Full Name], [Affiliation], [Institutional Email], [ORCID]))),
          ..au.enumerate().map(((i,a))=>{
            let addresses=lookup("author_addresses",a.name)
            let units=a.affiliation_list.map(unit).filter(ok).dedup().join("; ")
            let identity=orcid(a)
            (str(i+1),a.name,[#units#if ok(addresses){[#linebreak()#addresses]}],contact(a),identity)
          }).flatten())))
      }
      let corr=g("corresponding_author")
      let e=g("correspondence_email")
      if ok(corr) or ok(e){author-note([Corresponding Author:]);row([#corr #if ok(e){e}],n:12pt)}
      disclosure([Abstract],s("abstract"))
      if ok(kw){author-note([Keywords]);row(kw,n:12pt)}
      disclosure([Brief Biographical Notes (optional)],s("biography"))
      disclosure([Acknowledgements],s("acknowledgements"))
      author-note([Contributor Roles Taxonomy (CRediT)])
      table(columns:(1fr,1fr),
        table.header(strong([Role]),strong([Author(s) (initials)])),
        ..("Conceptualization","Methodology","Software","Validation","Formal analysis","Investigation","Resources","Data curation","Writing – Original Draft","Writing – Review & Editing","Visualization","Supervision","Project administration","Funding acquisition").map(role=>(role,lookup("credit",role))).flatten())
      author-note([Declaration on the Use of Artificial Intelligence (AI)])
      if ai in ("yes","no"){
        row([#strong[A. Disclosure statement:] #if ai=="yes"{[Yes]}else{[No]}],n:12pt)
      }else{row([#strong[A. Disclosure statement:] □ Yes　□ No],n:12pt)}
      if ai=="yes"{
        author-note([B. Structured disclosure])
        table(columns:(1fr,2fr),
          table.header(strong([Disclosure item]),strong([Details])),
          ..(("AI tool(s) and version(s)","ai_tools"),("Purpose","ai_purpose"),("Tasks performed","ai_tasks"),("Manuscript sections affected","ai_sections"),("Human oversight and verification","ai_oversight"),("Prohibited uses","ai_prohibited")).map(((label,k))=>(label,g(k))).flatten())
        disclosure([C. Narrative statement],g("ai_narrative"))
      }
      disclosure([D. Authors’ responsibility acknowledgment],g("ai_responsibility"))
    })
  }
  if mode!="title-page" or not named{
    let mark=label("jotmi-main-start")
    let last=label("jotmi-main-end")
    page(paper:"us-letter",margin:margins,header-ascent:26.35pt,
      header:row(text(fill:luma(127),emph([Document for blind peer review])),n:9pt,a:right),
      footer-descent:24.4pt,footer:context {
        let a=query(mark)
        let b=query(last)
        if a.len()>0 and b.len()>0{
          let first=a.first().location().page()
          let end=b.last().location().page()
          row(text(fill:luma(127),[Page #(here().page() - first + 1) of #(end - first + 1)]),n:9pt,a:right)
        }
      },{
      set par.line(numbering:n=>text(size:11pt,str(n)),numbering-scope:"document",number-clearance:18pt)
      [#metadata(none)#mark]
      row(strong(meta.title),n:16pt,below:10pt,sticky:true)
      let section(c)=row(strong(c),n:12pt,above:12pt,below:6pt,sticky:true)
      if ok(s("abstract")){section([Abstract]);s("abstract")}
      if ok(kw){section([Keywords]);row(kw,n:11pt,below:7pt)}
      set heading(numbering:"1.1")
      show heading: hd=>context {
        let n=if hd.numbering==none{[]}
          else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.6em)]}
        row(strong(n+hd.body),n:if hd.depth==1{14pt}else{12pt},above:if hd.depth==1{18pt}else{12pt},below:if hd.depth==1{9pt}else{6pt},sticky:true)
      }
      show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):it=>context {
        let gap=text.size+par.leading
        if it.placement==none {block(above:gap,below:gap,it)}
        else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
      }
      show figure.where(kind:table):set block(breakable:true)
      show figure: set par.line(numbering:none)
      show figure.caption: c=>block(width:100%,sticky:c.kind==table,{
        align(left,[
          #strong([#c.supplement #c.counter.display(c.numbering)])
          #linebreak()
          #emph(c.body)
        ])
      })
      set table(stroke:(x,y)=>if y==0{(top:.95pt,bottom:.45pt)}else{none},align:left+top,inset:5pt)
      show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      if ok(s("body")){s("body")}

      if ai in ("yes","no") or ok(g("ai_brief")){
        heading(level:1)[Declaration on the Use of Artificial Intelligence (AI)]
        if ai=="no"{row([Generative AI or large language models used: No.])}
        if ai=="yes"{row([Generative AI or large language models used: Yes.])}
        if ok(g("ai_brief")){g("ai_brief")}
      }
      if ok(s("bibliography")) or ok(s("bib_manual")){
        heading(level:1,numbering:none)[References]
        if ok(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:19pt,hanging-indent:0.5in,entry-spacing:19pt)}
        else{s("bib_manual")}
      }
      if ok(s("appendix")){
        let a=s("appendix")
        counter(heading).update(0)
        let app-num(..n)={
          let ns=n.pos()
          if ns.len()==1 {[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
        }
        set heading(numbering:app-num,supplement:[Appendix])
        if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading(numbering:none)[Appendix]}
        a
      }
      [#metadata(none)#last]
    })
  }
}
