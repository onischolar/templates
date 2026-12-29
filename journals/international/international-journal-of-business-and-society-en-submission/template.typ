#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let mode=g("export_mode",d:"main")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts.first()}else if authors.len()>0{authors.first()}else{none}
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let note-counter=counter("ijbs-endnote")
  set document(title:meta.title,author:authors.map(nm))
  show:oni-academic-defaults
  show:oni-figures
  set page(width:170mm,height:229mm,margin:(top:.75in,bottom:1.44in,left:.63in,right:.63in),
    numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:14.3pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:25.3pt,below:14.3pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,align(center,[#if h.numbering!=none{[#counter(heading).display(h.numbering). ]}#upper(h.body)]))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:11pt,style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(center)
  set table(align:center,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:n.body))<ijbs-endnote>#link(label("ijbs-note-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true)=context{
    let notes=query(<ijbs-endnote>).map(x=>x.value)
    if notes.len()>0 or (include-manual and has(s("notes"))){
      heading(numbering:none)[Endnotes]
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt)
      for n in notes{block(width:100%,[#metadata(none)#label("ijbs-note-"+str(n.index))#super(str(n.index)) #n.body])}
      if include-manual{s("notes")}
    }
  }
  let titlepart(details:true)={
    v(.5in)
    block(width:100%,sticky:true,below:20pt,{set par(first-line-indent:0pt,justify:false,leading:2.1pt,spacing:2.1pt);align(center,text(size:14pt,weight:"bold",upper(meta.title)))})
    if named and details{
      for a in authors{
        block(width:100%,below:12pt,{
          set text(size:12pt)
          set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
          align(center,{
            strong(nm(a))
            if a==primary{super[\*]}
            for u in aff(a){parbreak();u}
            if has(a.at("email",default:"")){parbreak();link("mailto:"+a.email,a.email)}
            if a==primary{
              if has(g("corresponding_postal_address")){parbreak();g("corresponding_postal_address")}
              if has(g("corresponding_phone")){parbreak();g("corresponding_phone")}
            }
          })
        })
      }
      if has(g("present_address")){align(center,g("present_address"));parbreak()}
      if has(s("correspondence")){block(width:100%,text(size:10pt,s("correspondence")))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
      if has(g("author_bio")){block(width:100%,g("author_bio"))}
    }
  }
  if mode=="questionnaire"{
    heading(numbering:none)[Questionnaire]
    s("questionnaire")
    endnotes(include-manual:false)
  }else if mode=="title-page"{titlepart();endnotes(include-manual:false)}
  else{
    titlepart(details:named)
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,below:14pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    s("body")
    s("tables")
    s("figures")
    if named{section([Acknowledgement],s("acknowledgements"));if has(s("funding")) or has(g("funding_statement")){heading(numbering:none)[Funding];s("funding");if has(g("funding_statement")){parbreak();g("funding_statement")}}}
    section([Competing Interests],fin("competing-interests"))
    section([Ethics Approval],fin("ethics-statement"))
    section([Data Availability],fin("data-availability"))
    if has(fin("ai-disclosure")) or (named and has(g("ai_disclosure"))){heading(numbering:none)[Declaration of Generative AI Use];fin("ai-disclosure");if named and has(g("ai_disclosure")){parbreak();g("ai_disclosure")}}
    endnotes()
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:14.3pt,hanging-indent:1cm)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        block(width:100%,sticky:true,above:24pt,below:12pt,context strong([Appendix #counter(heading).display("A") #h.body]))
      }
      s("appendix")
    }
    if has(s("questionnaire")){
      block(width:100%,above:14pt,[The questionnaire is provided separately in the Questionnaire export.])
    }
  }
}
