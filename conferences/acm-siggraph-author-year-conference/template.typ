#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-considerations", "anonymous-ethics-considerations"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let b=meta.is_blind
  let fmt=meta.at("manuscript_format",default:"manuscript")
  let single=fmt=="manuscript"
  let art=fmt=="asia-art"
  let g(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let face=("Linux Libertine O",)+latin-serif
  let sans=("Linux Biolinum O",)+latin-sans
  let line-pref=g("line_numbers")
  let numbered=if line-pref=="on"{true}else if line-pref=="off"{false}else{b}
  let running-title=if has(g("running_title")){g("running_title")}else{meta.title}
  let running-authors=if b{[Anonymous Author(s)]}else if has(g("running_authors")){g("running_authors")}else{names.join(", ")}
  let hdr=context if not art and here().page()>1{
    set text(font:if single{face}else{sans},size:if single{9pt}else{7pt})
    set par(first-line-indent:0pt,justify:false)
    let page-no=str(counter(page).get().first())
    if single{
      if calc.odd(here().page()){grid(columns:(1fr,auto),running-title,page-no)}
      else{grid(columns:(auto,1fr),column-gutter:12pt,page-no,align(right,running-authors))}
    }else{
      grid(columns:(1fr,1fr),align:(left,right),column-gutter:14pt,
        if calc.odd(here().page()){running-title}else{g("meeting_line")},
        if calc.odd(here().page()){g("meeting_line")}else{running-authors})
    }
  }
  let footer=context {
    set text(size:7pt)
    if art{
      align(center,[#if has(g("submission_id")) {[Submission ID: #g("submission_id") · ]}#meta.title])
    }else if single{
      let n=counter(page).get().first()
      if n==1{grid(columns:(1fr,auto),[Manuscript submitted to ACM],str(n))}
      else if calc.odd(n){align(right)[Manuscript submitted to ACM]}
      else{align(left)[Manuscript submitted to ACM]}
    }else if numbered{align(center,str(counter(page).get().first()))}
  }
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:if single{(inside:73.5pt,outside:110pt,top:94.4pt,bottom:100.5pt)}else{(x:53.8pt,top:82.8pt,bottom:74pt)},binding:left,columns:if single{1}else{2},
    header:hdr,header-ascent:if single{16pt}else{15pt},footer:footer,footer-descent:10pt,numbering:none)
  set columns(gutter:23.9pt)
  set text(font:face,size:9pt,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:if single{4.7pt}else{2pt},spacing:if single{4.7pt}else{2pt},justify:true)
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
  let front={
    set par(first-line-indent:0pt,leading:if single{5.4pt}else{2pt},spacing:2pt,justify:false)
    let titre=text(meta.title,font:sans,size:if single{12pt}else{17.2pt},weight:"bold")
    if single{titre}else{align(center,titre)}
    if has(g("subtitle")){
      let sub=text(g("subtitle"),font:sans,size:if single{11pt}else{12pt})
      linebreak()
      if single{sub}else{align(center,sub)}
    }
    v(if single{8pt}else{6pt})
    if b{
      if art{if has(g("submission_id")){align(center,[Submission ID: #g("submission_id")])}}else if single{text([ANONYMOUS AUTHOR(S)],font:sans,size:10.9pt)}else{align(center,text([Anonymous Author(s)],size:12pt))}
    }else if single{
      for a in authors{
        block(above:3pt,below:3pt,{
          text(upper(a.name),font:sans,size:10.9pt)
          if has(unit(a)){[, #unit(a)]}
        })
      }
    }else{
      for row in authors.chunks(3){
        grid(columns:row.map(_=>1fr),column-gutter:11pt,..row.map(a=>align(center,{
          set text(size:10pt)
          text(a.name,size:12pt)
          if art {
            let i=authors.position(x=>x==a)
            let role=g("author_roles").split(";").at(i,default:"")
            let address=g("author_addresses").split(";").at(i,default:"")
            if has(role){linebreak();role}
            if has(address){linebreak();address}
          }
          if has(unit(a)){linebreak();unit(a)}
          if has(a.at("location",default:"")){linebreak();a.location}
          if has(a.at("email",default:"")){linebreak();link("mailto:"+a.email,a.email)}
        })))
        v(8pt)
      }
    }
    if b and has(slot("teaser-blind")){slot("teaser-blind")}
    if not b and has(slot("teaser")){slot("teaser")}
  }
  if single{front;v(11pt)}else{place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,front))}
  set par.line(numbering:if numbered{n=>text(str(n),size:6pt,fill:red)}else{none},number-clearance:15pt,numbering-scope:"document")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:x=>context{
    let l=x.level
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      text([#lead#x.body. ],font:sans,size:9pt,style:"italic")
    }else{
      block(above:if single{10pt}else{7.5pt},below:if single{5pt}else{3pt},sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        text([#lead#x.body],font:if single{sans}else{face},size:if single{9pt}else{10.9pt},weight:"bold")
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);x}
  if has(slot("abstract")){
    block(above:if single{8pt}else{5pt},below:if single{8pt}else{6pt},{
      set text(size:if single{8pt}else{9pt})
      set par(first-line-indent:0pt,leading:if single{4.5pt}else{2pt})
      if not single{section([Abstract],slots.abstract)}else{slots.abstract}
    })
  }
  let front-label(t,x)=block(above:5pt,below:5pt,{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:if single{4.5pt}else{2pt},justify:false)
    strong(t)
    if t==[ACM Reference Format:]{linebreak()}
    else{h(0.3em)}
    x
  })
  if has(g("ccs_concepts")){front-label([CCS Concepts:],g("ccs_concepts"))}
  if meta.keywords_list.len()>0{front-label([Additional Key Words and Phrases:],meta.keywords_list.join(", "))}
  if not b and has(g("reference_format")){front-label([ACM Reference Format:],g("reference_format"))}
  if not b and single{
    let contact=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name: #link("mailto:"+a.email,a.email)])
    if contact.len()>0{front-label([Author contacts:],contact.join("; "))}
  }
  if not b and has(g("publication_footer")){
    let rights=block(width:100%,{set text(size:7pt);set par(first-line-indent:0pt,justify:false,leading:1.5pt);line(length:36pt,stroke:.4pt);g("publication_footer")})
    if single{rights}else{place(bottom+left,scope:"column",float:true,clearance:4pt,rights)}
  }
  show figure.caption:set text(font:if single{sans}else{face},size:if single{8pt}else{9pt},weight:if single{"regular"}else{"bold"})
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:image):set figure(supplement:if single{[Fig.]}else{[Figure]})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:if single{[. ]}else{[: ]})
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show raw:set text(font:mono-stack)
  let run(c)={
    let h=false
    for x in c.at("children",default:(c,)){
      if x.func()==heading and x.depth in (3,4){parbreak();x;h=true}
      else if not h or x.func() not in (parbreak,linebreak){x;h=false}
    }
  }
  run(slots.body)
  if has(slot("ethics-considerations")){section([Ethical Considerations],slot("ethics-considerations"))}
  let data=slot(if b{"data-availability-blind"}else{"data-availability"})
  if has(data){section([Data Availability],data)}
  let ai=slot("ai-use")
  let ack=slot("acknowledgements")
  let anon=slot("anonymous-acknowledgements")
  if (not b and has(ack)) or has(anon) or has(ai){
    heading(numbering:none)[Acknowledgments]
    if not b and has(ack){ack;parbreak()}
    if has(anon){anon;parbreak()}
    if has(ai){ai}
  }
  if has(slots.bibliography){
    section([References],render-bib(slots.bibliography,size:8pt,leading:if single{4.5pt}else{2pt},entry-spacing:if single{4.5pt}else{2pt},hanging-indent:14pt))
  }else if has(slot("bib_manual")){section([References],slot("bib_manual"))}
  if has(slot("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    slots.appendix
  }
}
