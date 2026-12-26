#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("body_language", default: "English") != "Hawaiian" { "abstract-en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let student=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let genre=m("genre",d:"Dissertation")
  let master=genre=="Thesis"
  let degree=if has(m("degree")){m("degree")}else if master{"Master of Arts"}else{"Doctor of Philosophy"}
  let major=m("major")
  let year=m("year")
  let date=if has(year){m("month",d:"May")+" "+year}else{""}
  let chair=if named{m("chair")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let haw=m("body_language",d:"English")=="Hawaiian"
  let lead=if m("spacing",d:"1.5")=="Double"{15.6pt}else{8.7pt}
  let first=if m("indent",d:"0.5 inches")=="No indent"{0pt}else{.5in}
  let gap=if first==0pt{lead+6pt}else{lead}
  let fontset=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let center-caps=m("caption_alignment",d:"Left")=="Centered"
  let ch-num=if m("chapter_numbers",d:"1, 2, 3")=="I, II, III"{"I"}else{"1"}
  let by-chapter=m("figure_numbers",d:"By chapter")=="By chapter"
  let app-state=state("uhm-appendix",false)
  let app-single=state("uhm-single-appendix",false)
  let fig-num(n)={
    let ch=calc.max(1,counter(heading).get().first())
    if by-chapter{
      if app-state.get(){numbering("A.1",if app-single.get(){1}else{ch},n)}
      else{numbering("1.1",ch,n)}
    }else{str(n)}
  }
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    let tables=query(figure.where(kind:table).before(here()))
    let number=fig-num(counter(figure.where(kind:table)).get().first())
    if tables.len()>0 and tables.last().caption!=none{
      let caption=tables.last().caption.body
      block(width:100%,inset:(bottom:4pt),align(if center-caps{center}else{left},[Table #number. (Continued) #caption]))
    }
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(student){(student,)}else{()})
  set text(font:fontset,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set par(leading:lead,spacing:gap,first-line-indent:(amount:first,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(c)=if c==none{()}else if c.has("children"){c.children}else{(c,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let raw(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(raw).join("")}else{""}
  show link:l=>if type(l.dest)==str{
    l.body
    if raw(l.body)!=l.dest{[ (#l.dest)]}
  }else{l}
  let is-part(x)=lev(x)==1 and raw(x.body).match(regex("(?i)^part\\s+[ivxlcdm0-9]+([: .-].*)?$"))!=none
  let active=("dedication","acknowledgements","abstract","abstract-en","symbols","abbreviations","preface","body","appendix","endnotes","glossary","bibliography","index").any(k=>has(s(k)))
  let folio(fmt)=context align(center,counter(page).display(fmt))
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    v(if master{1.2fr}else{.7fr})
    if has(title){
      {
        set par(leading:15.6pt,spacing:15.6pt)
        upper(title)
      }
      v(if master{.8fr}else{1.3fr})
    }
    [A #upper(genre) SUBMITTED TO THE GRADUATE DIVISION OF THE]
    linebreak()
    if master{
      [UNIVERSITY OF HAWAIʻI AT MĀNOA IN PARTIAL FULFILLMENT]
      linebreak()
      [OF THE REQUIREMENTS FOR THE DEGREE OF]
    }else{
      [UNIVERSITY OF HAWAIʻI AT MĀNOA IN PARTIAL FULFILLMENT OF THE]
      linebreak()
      [REQUIREMENTS FOR THE DEGREE OF]
    }
    v(15.6pt)
    upper(degree)
    if has(major){
      v(15.6pt)
      [IN]
      v(15.6pt)
      upper(major)
    }
    if has(date){v(29.4pt);if master{upper(date)}else{date}}
    if has(student){
      v(if master{1.6fr}else{1fr})
      [By]
      v(15.6pt)
      student
    }
    if has(chair) or committee.len()>0{
      v(29.4pt)
      [#genre Committee:]
      v(15.6pt)
      if has(chair){
        [#chair.replace(regex(", [Cc]hairperson$"),""), Chairperson]
        if committee.len()>0{linebreak()}
      }
      committee.join(linebreak())
    }
    if has(m("keywords",d:())){v(29.4pt);[Keywords: #m("keywords")]}
    v(10pt)
  })
  let major-title(x,listed:true,kind:[Front matter],distance:lead)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:kind)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(above:0pt,below:distance,sticky:true)
    align(center,heading(x))
  }
  if active{
    set page(numbering:"i",margin:(top:1in,left:1in,right:1in,bottom:90pt),footer:folio("i"),footer-descent:3.5pt)
    counter(page).update(2)
    fresh()
    if named and m("copyright",d:false) and has(student){
      align(horizon+center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        [Copyright #if has(year){year}]
        linebreak()
        [by]
        linebreak()
        student
      })
      fresh()
    }
    for (k,x,listed) in (("dedication",[DEDICATION],false),("acknowledgements",[ACKNOWLEDGMENTS],true)){
      if named and has(s(k)){major-title(x,listed:listed);s(k);fresh()}
    }
    if has(s("abstract")){
      major-title(if haw{[HŌʻULUʻULU MANAʻO]}else{[ABSTRACT]},distance:15.6pt)
      {
        set text(lang:if haw{"haw"}else{"en"})
        set par(leading:15.6pt,spacing:if first==0pt{21.6pt}else{15.6pt})
        s("abstract")
      }
      fresh()
    }
    if has(s("abstract-en")){
      major-title([ABSTRACT],distance:15.6pt)
      {
        set text(lang:"en")
        set par(leading:15.6pt,spacing:if first==0pt{21.6pt}else{15.6pt})
        s("abstract-en")
      }
      fresh()
    }
    let outline-style(x,fig:false)={
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      show outline.entry:it=>{
        let cap=it.element.func()==heading and it.element.supplement in ([Chapter],[Appendix])
        let pref=if cap and it.element.supplement==[Chapter]{[CHAPTER #it.prefix().]}
        else if cap and it.element.supplement==[Appendix]{
          if it.element.numbering==none{[APPENDIX:]}else{[APPENDIX #it.prefix():]}
        }else{it.prefix()}
        let body=if cap or (it.element.func()==heading and it.element.supplement==[Part]){upper(it.body())}else{it.body()}
        block(above:if fig{15.6pt}else if it.level==1{15.6pt}else{3pt},below:1.8pt,
          link(it.element.location(),it.indented(pref,[#body #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
      }
      x
    }
    if seq(s("body")).any(x=>lev(x)>0) or ("appendix","bibliography","endnotes","glossary").any(k=>has(s(k))){
      major-title([TABLE OF CONTENTS],listed:false)
      outline-style(outline(title:none,target:heading.where(outlined:true),indent:18pt))
      fresh()
    }
    context{
      for (kind,x) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          major-title(x)
          outline-style(outline(title:none,target:figure.where(kind:kind,outlined:true),indent:18pt),fig:true)
          fresh()
        }
      }
    }
    for (k,x) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS]),("preface",[PREFACE])){
      if has(s(k)){major-title(x);s(k);fresh()}
    }
    if ("body","appendix","endnotes","glossary","bibliography","index").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set text(lang:if haw{"haw"}else{"en"})
      set heading(numbering:"1.1",outlined:true,supplement:[Section])
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
        set text(size:12pt,weight:"bold")
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        [CHAPTER #numbering(ch-num,counter(heading).at(h.location()).first())]
        if m("chapter_form",d:"Two lines")=="One line"{[. #upper(h.body)]}
        else{linebreak();upper(h.body)}
      }))
      show heading.where(level:2):set text(size:12pt,weight:"bold")
      show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
      show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
      let subsel=selector(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4))
      show subsel:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show subsel:set block(above:lead+10.35pt,below:lead,sticky:true)
      show figure:set block(above:lead,below:lead)
      set figure(numbering:n=>fig-num(n),gap:8pt)
      set math.equation(numbering:n=>[(#fig-num(n))])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        align(if center-caps{center}else{left},[
          #if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering).]} #c.body
        ])
      })
      set table(align:left+top,inset:(x:5pt,y:4pt))
      show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      show footnote.entry:set text(size:10pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      for item in seq(s("body")){
        let d=lev(item)
        if is-part(item){
          fresh()
          {
            set page(numbering:none,footer:none)
            set heading(numbering:none,supplement:[Part])
            show heading.where(level:1):h=>align(horizon+center,text(size:12pt,weight:"bold",upper(h.body)))
            item
            fresh()
          }
        }else if d==1{
          fresh()
          if by-chapter{reset()}
          set heading(numbering:ch-num,supplement:[Chapter])
          item
        }else{item}
      }
      if has(s("appendix")){
        fresh()
        app-state.update(true)
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let count=app.filter(x=>lev(x)==1).len()
        app-single.update(count<=1)
        let app-format(h)=block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:12pt,weight:"bold",[
          #if count>1{[APPENDIX #numbering("A",counter(heading).at(h.location()).first()):]}else{[APPENDIX:]} #upper(h.body)
        ])))
        if count==0{
          major-title([APPENDIX],kind:[Appendix])
          if by-chapter{reset()}
        }
        for item in app{
          let d=lev(item)
          if d==1{
            fresh()
            if by-chapter{reset()}
            set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
            show heading.where(level:1):app-format
            item
          }else if d>1{
            set heading(numbering:if count>1{"A.1"}else{none},supplement:[Appendix section])
            item
          }else{item}
        }
      }
      for (k,x) in (("endnotes",[NOTES]),("glossary",[GLOSSARY]),("bibliography",[REFERENCES]),("index",[INDEX])){
        if has(s(k)){
          fresh()
          {
            set heading(numbering:none,supplement:[End matter])
            show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:12pt,weight:"bold",h.body)))
            heading(x)
          }
          if k=="bibliography"{render-bib(s(k),size:12pt,leading:1.8pt,entry-spacing:lead,hanging-indent:.5in)}
          else{s(k)}
        }
      }
    }
  }
}
