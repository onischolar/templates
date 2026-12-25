#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let he=meta.at("lang_code",default:"he")=="he"
  let tr(a,b)=if he {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let articles=val("form")=="articles"
  let base=if val("spacing")=="double" {24pt} else {18pt}
  let lead=base - 12pt
  let font=if val("font")=="sans" {("Arial",)+latin-sans} else {("Times New Roman",)+latin-serif}
  let work=("acknowledgements","abstract","summary-other","abbreviations","body","papers","additional-results","discussion","bibliography","appendix").any(has) or val("title_other")!=""
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[],"") {tr([עבודת דוקטור],[Doctoral dissertation])} else {meta.title},author:authors)
  set text(font:font,size:12pt,lang:tr("he","en"),dir:tr(rtl,ltr),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  show link:set text(fill:black)
  let logo()=if has("cover-logo") {
    show figure:set figure(numbering:none,outlined:false)
    show figure:set block(above:0pt,below:0pt)
    show figure.caption:_=>none
    align(center,block(width:45mm,get("cover-logo")))
  }
  let cover(other:false)={
    let h=if other {not he} else {he}
    let choose(a,b)=if h {a} else {b}
    let k(x)=if other {val(x+"_other")} else {val(x)}
    let title=if other {val("title_other")} else {meta.title}
    let author=if not named {""} else if other {val("author_other")} else if authors.len()>0 {authors.join(", ")} else {""}
    let date=if other and val("date_other")=="" {val("date")} else {k("date")}
    set text(lang:choose("he","en"),dir:choose(rtl,ltr))
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    align(center,{
      logo()
      block(text(size:14pt,weight:"bold",choose([אוניברסיטת תל אביב],[TEL AVIV UNIVERSITY])))
      if k("faculty")!="" {block(k("faculty"))}
      if k("department")!="" {block(k("department"))}
      v(48pt)
      if title not in (none,[],"") {block(text(size:16pt,weight:"bold",if h {title} else {upper(title)}))}
      v(28pt)
      block(choose([חיבור לשם קבלת התואר "דוקטור לפילוסופיה"],[THESIS SUBMITTED FOR THE DEGREE OF DOCTOR OF PHILOSOPHY]))
      if author!="" {block(choose([מאת],[BY]));block(text(size:14pt,weight:"bold",author))}
      v(18pt)
      if named and k("advisor")!="" {block([#choose([בהנחיית],[UNDER THE SUPERVISION OF]) #k("advisor")])}
      v(1fr)
      block(choose([הוגש לסנאט אוניברסיטת תל אביב],[SUBMITTED TO THE SENATE OF TEL AVIV UNIVERSITY]))
      if named and date!="" {block(date)}
      v(15mm)
    })
  }
  cover()
  if work {
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
    set heading(numbering:"1.1",supplement:tr([פרק],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:lead - 2pt,below:lead)
    show heading.where(level:3):set text(size:12pt)
    let front(k,t)=if has(k) {heading(level:1,numbering:none,t);get(k);pagebreak(weak:true)}
    if named {front("acknowledgements",tr([תודות],[Acknowledgments]))}
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([תוכן העניינים],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    front("abstract",tr([תקציר],[Abstract]))
    front("abbreviations",tr([רשימת קיצורים וסימנים],[List of Abbreviations and Symbols]))
    context if has("body") and query(figure.where(kind:image)).len()>0 {heading(level:1,numbering:none,outlined:false,tr([רשימת איורים],[List of Figures]));outline(target:figure.where(kind:image),title:none);pagebreak(weak:true)}
    context if has("body") and query(figure.where(kind:table)).len()>0 {heading(level:1,numbering:none,outlined:false,tr([רשימת טבלאות],[List of Tables]));outline(target:figure.where(kind:table),title:none);pagebreak(weak:true)}
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
    show heading.where(level:1):h=>{pagebreak(weak:true);if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)};h}
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:tr(right,left)+top)
    show table.cell:set text(size:11pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:4pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:tr(left,right))
    if has("body") {
      set par(spacing:lead + 6pt)
      show table.cell: set par(spacing:lead)
      show figure.caption: set par(spacing:lead)
      show footnote.entry: set par(spacing:lead)
      show heading: set block(above:lead + 8pt)
      show heading.where(level:2): set block(above:lead + 8pt)
      get("body")
    }
    if articles and has("papers") {heading(level:1,tr([המאמרים],[The Articles]));get("papers")}
    if has("additional-results") {heading(level:1,tr([תוצאות נוספות],[Additional Results]));get("additional-results")}
    if has("discussion") {heading(level:1,tr([דיון וסיכום],[Discussion and Summary]));get("discussion")}
    if has("bibliography") {heading(level:1,numbering:none,tr([ספרות],[References]));render-bib(get("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)}
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([נספח],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:lead + 6pt)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + 8pt)
        show heading.where(level:2): set block(above:lead + 8pt)
        get("appendix")
      }
    }
    if not articles and has("papers") {heading(level:1,numbering:none,tr([נספח מאמרים],[Appendix: Articles]));get("papers")}
    if has("summary-other") or val("title_other")!="" {
      pagebreak(weak:true)
      set page(numbering:none,footer:none,header:none)
      if has("summary-other") {
        set text(lang:tr("en","he"),dir:tr(ltr,rtl))
        set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
        heading(level:1,numbering:none,tr([Abstract],[תקציר]))
        get("summary-other")
        pagebreak(weak:true)
      }
      cover(other:true)
    }
  }
}
