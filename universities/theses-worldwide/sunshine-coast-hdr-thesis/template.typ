#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(present)}
  let awards=(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",other:m("award_title",d:"Research Degree"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let fs=12pt
  let lead=8.7pt
  let family=if m("typeface",d:"sans")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let publication=m("publication_mode",d:"traditional")=="publication"
  let actual(k,p)=if present(s(k)){s(k)}else{m(p)}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(x:30mm,y:20mm),numbering:"1",number-align:bottom+center)
  set text(font:family,size:fs,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:if indent{(amount:.5in,all:true)}else{0pt})
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let subfront(title,body,listed:true)={
    if present(body){
      set heading(numbering:none,outlined:listed)
      show heading:set text(size:12pt,weight:"bold")
      show heading:it=>underline(it)
      heading(title)
      body
    }
  }
  let front(title,body,listed:true)={
    if present(body){
      jump()
      subfront(title,body,listed:listed)
    }
  }
  align(center,{
    set text(font:("Arial",)+latin-sans,size:12pt)
    set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
    if m("cover_logo",d:"none")=="provided" and present(s("cover-logo")){
      show image:set image(alt:"University of the Sunshine Coast authorised logo supplied by the candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      block(width:100%,height:169pt,align(top+center,s("cover-logo")))
    }else{v(169pt)}
    if present(m("title")){strong(m("title"))}
    if present(m("subtitle")){linebreak();strong(m("subtitle"))}
    if names.len()>0{parbreak();names.join(", ")}
    if present(m("academic_degrees")){parbreak();m("academic_degrees")}
    v(186pt)
    emph[A thesis submitted for the degree of #award at]
    linebreak()
    emph[The University of the Sunshine Coast#if present(m("year")){[ in #str(m("year"))]}]
    if present(m("department")){linebreak();m("department")}
    if present(m("research_centre")){linebreak();m("research_centre")}
  })
  jump()
  if present(s("abstract")){front([Abstract],s("abstract"))}
  if not meta.is_blind{
    front([Declaration of originality by author],actual("declaration","declaration_text"))
    front([Statement on the use of Generative AI in thesis preparation],actual("gen-ai-statement","gen_ai_note"))
    front([Publications included in this thesis],actual("publications","published_note"))
    if present(actual("submitted-manuscripts","submitted_note")) or present(actual("other-publications","other_publications_note")) or present(actual("contribution","contribution_note")){
      jump()
      subfront([Submitted manuscripts included in this thesis],actual("submitted-manuscripts","submitted_note"))
      subfront([Other publications during candidature],actual("other-publications","other_publications_note"))
      subfront([Contributions by others to the thesis],actual("contribution","contribution_note"))
    }
    if present(actual("previous-degree","previous_degree_note")) or present(actual("ethics","ethics_note")){
      jump()
      subfront([Statement of parts of the thesis submitted to qualify for the award of another degree],actual("previous-degree","previous_degree_note"))
      subfront([Research Involving Human or Animal Subjects],actual("ethics","ethics_note"))
    }
    if present(s("acknowledgements")) or present(s("dedication")){
      jump()
      subfront([Acknowledgements],s("acknowledgements"))
      subfront([Dedication],s("dedication"),listed:false)
    }
    front([Financial support],actual("financial-support","financial_note"))
  }
  if present(m("keywords")) or present(s("anzsrc")) or present(s("for-classification")){
    jump()
    subfront([Keywords],m("keywords"))
    subfront([Australian and New Zealand Standard Research Classifications (ANZSRC)],s("anzsrc"))
    subfront([Fields of Research (FoR) Classification],s("for-classification"))
  }
  {
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false)
    }
    context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump()}
          x
        }
      }
      set figure(gap:6pt)
      show figure.where(kind:table):set figure(numbering:"1")
      show figure.where(kind:image):set figure(numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      set math.equation(numbering:"(1)")
      show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      if present(s("body")){output(s("body"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,[Bibliography])
        render-bib(s("bibliography"),size:fs,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
      }
      if present(s("appendix")){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
        output(s("appendix"))
      }
    }
  }
}
