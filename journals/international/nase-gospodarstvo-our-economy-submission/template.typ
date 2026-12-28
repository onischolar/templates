#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figure")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:1.8pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:1.8pt,entry-spacing:1.8pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  let title-page(notes:true)={
    align(center,text(size:14pt,weight:"bold",meta.title))
    if not meta.is_blind{
      for a in au{
        strong(a.name)
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
        if has(a.at("orcid",default:"")){parbreak();a.orcid}
        if has(a.at("email",default:"")){parbreak();a.email}
        if a.at("corresponding",default:false){if notes{footnote([Corresponding author])}else{[ (Corresponding author)]}}
        parbreak()
      }
      for k in ("academic_title","postal_address","telephone"){if has(g(k)){g(k);parbreak()}}
      s("author-note")
      field([Acknowledgments],s("acknowledgements"))
      field([Funding],s("funding"))
    }
  }
  if part=="title"{title-page()}
  else{
    show footnote.entry:none
    set footnote.entry(separator:[])
    if part=="complete"{title-page(notes:false);pagebreak(weak:true)}
    align(center,text(size:14pt,weight:"bold",meta.title))
    if part=="main" and not meta.is_blind{
      authors()
      for k in ("academic_title","postal_address","telephone"){if has(g(k)){g(k);parbreak()}}
      field([Acknowledgments],s("acknowledgements"))
      field([Funding],s("funding"))
    }
    abstract([Abstract],s("abstract"),meta.keywords_list.join(", "))
    if has(g("jel_codes")){parbreak();[*JEL codes:* #g("jel_codes")]}
    {
      show footnote:f=>context{
        let n=counter(footnote).get().first()
        [#metadata((n:n,body:f.body))<ngoe-note>#link(label("ngoe-note-"+str(n)),super(str(n)))]
      }
      field([Introduction],s("introduction"))
      s("body")
      field([Conclusions],s("conclusion"))
      if not meta.is_blind{field([Data availability],s("data-availability"))}
      field([Conflict of interest],s("competing-interests"))
      field([Ethics],s("ethics-statement"))
      s("figures");s("tables");s("figure-legends")
      context{
        let notes=query(<ngoe-note>).map(x=>x.value)
        if notes.len()>0 or has(s("notes")){
          heading(level:1,numbering:none,[Endnotes])
          for n in notes{[#metadata(none)#label("ngoe-note-"+str(n.n))#super(str(n.n)) #n.body];parbreak()}
          s("notes")
        }
      }
      bib-section([References])
      appendix()
    }

  }
}
