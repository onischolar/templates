#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let kind=if doctor{"dissertation"}else{"thesis"}
  let field=get("field")
  let year=get("year")
  let advisors=if named and has(get("advisor")){get("advisor").split(";")}else{()}
  let members=if named and has(get("members")){get("members").split(";")}else{()}
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let body-exists=("introduction","body","conclusion","endnotes","appendix","non-print-sources").any(present) or bib
  let full=body-exists or ("abstract","acknowledgements","dedication").any(present)
  let size=if get("font_size",default:"12")=="11"{11pt}else{12pt}
  let single=.15*size
  let leading=1.3*size
  let jump()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  let fields(c)=for p in c.split(";"){if has(p){p;parbreak()}}
  let cover(abstract:false)=align(center,{
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    v(28pt)
    if has(meta.title){meta.title;parbreak()}
    v(leading)
    if has(author){[By];parbreak();v(leading);author;parbreak()}
    if named and has(get("prior_degrees")){fields(get("prior_degrees"))}
    v(35pt)
    if advisors.len()>0{
      let a=if has(get("advisor_credentials")){get("advisor_credentials").split(";")}else{advisors}
      for n in a{[Advisor: #n];parbreak()}
    }
    v(1fr)
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      if abstract{[An abstract of];parbreak()}
      [A #kind submitted to the Faculty of the];parbreak()
      [James T. Laney School of Graduate Studies of Emory University];parbreak()
      [in partial fulfillment of the requirements for the degree of];parbreak()
      degree
      if has(field){parbreak();[in];parbreak();fields(field)}
      if has(year){parbreak();year}
    }
    v(72pt)
  })
  show heading:set text(size:size,weight:"bold")
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(if it.level==1{center}else{left},it)
  })
  let title(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  if full{
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      strong[Distribution Agreement]
      parbreak()
      v(leading)
      [In presenting this thesis or dissertation as a partial fulfillment of the requirements for an advanced degree from Emory University, I hereby grant to Emory University and its agents the non-exclusive license to archive, make accessible, and display my thesis or dissertation in whole or in part in all forms of media, now or hereafter known, including display on the world wide web. I understand that I may select some access restrictions as part of the online submission of this thesis or dissertation. I retain all ownership rights to the copyright of the thesis or dissertation. I also retain the right to use in future works (such as articles or books) all or part of this thesis or dissertation.]
      v(72pt)
      [Signature:]
      parbreak()
      v(16pt)
      grid(columns:(3fr,1fr,1.6fr),column-gutter:16pt,align:left+top,
        block(width:100%,{line(length:100%,stroke:.5pt);parbreak();author}),
        [],
        block(width:100%,{line(length:100%,stroke:.5pt);parbreak();[Date]})
      )
    }
    jump()
    align(center,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      if has(meta.title){meta.title;parbreak()}
      v(leading)
      if has(author){[By];parbreak();v(leading);author;parbreak()}
      degree
      if has(field){parbreak();fields(field)}
      v(leading)
      let signature(n,r)=block(width:100%,above:0pt,below:0pt,align(center,{
        v(16pt)
        line(length:100%,stroke:.5pt+black)
        parbreak()
        n
        parbreak()
        r
      }))
      let role=if advisors.len()>1{[Co-Advisor]}else{[Advisor]}
      for a in advisors{block(width:60%,signature(a,role));v(12pt)}
      if members.len()>4{
        grid(columns:(1fr,1fr),column-gutter:24pt,row-gutter:12pt,align:center+top,
          ..members.map(x=>signature(x,[Committee Member])))
      }else{
        for m in members{block(width:60%,signature(m,[Committee Member]));v(12pt)}
      }
      v(leading)
      [Accepted:]
      parbreak()
      block(width:65%,signature(get("dean",default:"Kimberly Jacob Arriola, Ph.D, MPH"),[Dean of the James T. Laney School of Graduate Studies]))
      v(18pt)
      line(length:30%,stroke:.5pt)
      parbreak()
      [Date]
    })
    jump()
    cover(abstract:true)
    jump()
    if present("abstract"){
      align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        title([Abstract])
        if has(meta.title){meta.title;parbreak()}
        if has(author){[By #author]}
      })
      v(leading)
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        src("abstract")
      }
      jump()
    }
  }
  cover()
  if full{
    jump()
    let front(k,c)=if present(k){title(c);src(k);jump()}
    if named{
      front("dedication",[Dedication])
      front("acknowledgements",[Acknowledgments])
    }
    let contents(sel,depth:4)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:24pt)
    }
    if body-exists or present("abstract"){
      title([Table of Contents])
      contents(heading.where(outlined:true))
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      title(c)
      contents(sel)
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    if body-exists{
      set page(numbering:"1",header:context align(right,counter(page).display("1")),header-ascent:18pt,footer:none)
      counter(page).update(1)
      jump()
      let chapter-number(..n)={
        let a=n.pos()
        if a.len()==1{[Chapter #a.first():]}else{numbering("1.1",..a)}
      }
      let appendix-number(..n)={
        let a=n.pos()
        if a.len()==1{[Appendix #numbering("A",a.first()):]}else{numbering("A.1",..a)}
      }
      set heading(numbering:chapter-number,supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,{
        set par(leading:single,first-line-indent:0pt)
        it
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set text(size:10pt)
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
      counter(heading).update(0)
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(src("introduction"))
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        jump()
        if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(src("conclusion"))
      }
      if present("endnotes"){jump();title([Endnotes],listed:true);src("endnotes")}
      if bib{
        jump()
        title([Bibliography],listed:true)
        render-bib(b,size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("non-print-sources"){
        jump()
        title([Non-print Sources],listed:true)
        src("non-print-sources")
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:appendix-number,supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Section])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
