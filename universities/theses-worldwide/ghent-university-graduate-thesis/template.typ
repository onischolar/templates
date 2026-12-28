#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(n,e)=if nl {n} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let print=val("edition")=="print"
  let joint=val("degree_mode")=="joint"
  let work=("dedication","acknowledgements","preface","abstract","summary-nl","summary-en","abbreviations","body","bibliography","appendix","vita","publications","funding").any(has)
  let text-list(k)=val(k).split(regex(";[ ]*")).filter(x=>x!="")
  let member-list(k)={
    for x in text-list(k) {block(x)}
  }
  let logo(k,h)=if has(k) {
    {
      show figure:set figure(numbering:none,outlined:false)
      show figure:set align(left)
      show figure.caption:_=>none
      show image:set image(height:h,width:auto,fit:"contain")
      s(k)
    }
  }
  let cover-degree=if joint and val("partner_degree")!="" {
    tr([Proefschrift voorgelegd met het oog op het behalen van de graden van],[Doctoral dissertation submitted to obtain the academic degrees of])
  } else {
    tr([Proefschrift voorgelegd met het oog op het behalen van de graad van],[Doctoral dissertation submitted to obtain the academic degree of])
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[Ghent University Doctoral Thesis]} else {meta.title},author:names)
  set text(font:latin-serif,size:10.5pt,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:160mm,height:240mm,margin:(top:10mm,bottom:10mm,left:10mm,right:10mm),numbering:none,binding:left)
  set par(justify:false,leading:2pt,spacing:2pt)
  show link:set text(fill:black)
  if work and print {
    v(1fr)
    pagebreak()
    v(1fr)
    pagebreak()
  }
  {
    set text(font:("UGent Panno Text",)+latin-sans,size:10pt)
    set par(justify:false,leading:2pt)
    block(height:10mm,if val("logo_mode")!="shared" {
      if has("faculty-logo") {logo("faculty-logo",10mm)}
      else {text(fill:rgb("#89bcd9"),size:10pt,weight:"bold",tr([FACULTEIT INGENIEURSWETENSCHAPPEN EN ARCHITECTUUR],[FACULTY OF ENGINEERING AND ARCHITECTURE]))}
    })
    v(74mm)
    block(width:118mm,{
      block(text(size:12pt,weight:"semibold",meta.title))
      if val("volume")!="" {align(right,[#tr([Deel],[Volume]) #val("volume")])}
      if meta.at("subtitle",default:"") not in (none,[], "") {block(meta.subtitle)}
      v(14pt)
      if names.len()>0 {align(right,text(size:12pt,weight:"semibold",names.join(", ")))}
      v(14pt)
      if val("degree")!="" {
        block(cover-degree)
        block(val("degree"))
        if joint and val("partner_degree")!="" {block([#tr([en],[and]) #val("partner_degree")])}
      } else {block(tr([Doctoraatsproefschrift],[Doctoral dissertation]))}
      if named and text-list("supervisors").len()>0 {
        v(10pt)
        block(text(weight:"semibold",if text-list("supervisors").len()>1 {tr([Promotoren],[Supervisors])} else {tr([Promotor],[Supervisor])}))
        v(5pt)
        block(text-list("supervisors").join(" - "))
        member-list("department")
      }
    })
    v(1fr)
    if val("date")!="" {block(val("date"))}
    v(13.5mm)
    grid(columns:(1fr,1fr),column-gutter:6mm,align:(left,bottom+right),
      if has("university-logo") {logo("university-logo",22mm)}
      else {text(size:12pt,weight:"bold",fill:rgb("#1e64c8"),tr([UNIVERSITEIT GENT],[GHENT UNIVERSITY]))},
      if joint and has("partner-logo") {logo("partner-logo",20mm)})
  }
  if work {
    if print or ("isbn","nur","deposit").any(k => val(k)!="") {
      pagebreak(weak:true)
      set text(font:("UGent Panno Text",)+latin-sans,size:10pt)
      v(1fr)
      if val("isbn")!="" {block([ISBN #val("isbn")])}
      if val("nur")!="" {block([NUR #val("nur")])}
      if val("deposit")!="" {block([Wettelijk depot: #val("deposit")])}
      v(35mm)
    }
    pagebreak(weak:true)
    {
      set text(font:("UGent Panno Text",)+latin-sans,size:10pt)
      set par(justify:false,leading:3pt)
      block(inset:(left:10mm,right:10mm),{
        v(44mm)
        block(text(size:14pt,weight:"semibold",tr([Leden van de examencommissie],[Members of the Examination Board])))
        let group(title,k,fall:none)={
          let members=if text-list(k).len()>0 {text-list(k)} else if fall!=none {text-list(fall)} else {()}
          if named and members.len()>0 {
            v(30pt)
            block(text(size:12pt,weight:"semibold",title))
            v(17pt)
            block(inset:(left:10mm),{for x in members {block(x)}})
          }
        }
        v(12pt)
        group(tr([Voorzitter],[Chair]),"chair")
        group(tr([Andere stemgerechtigde leden],[Other members entitled to vote]),"members")
        group(tr([Promotor(en)],[Supervisors]),"committee_supervisors",fall:"supervisors")
      })
    }
    if print {
      pagebreak(weak:true)
      v(1fr)
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(inside:22.5mm,outside:22.5mm,top:24mm,bottom:24mm),numbering:"i",number-align:center)
    set par(justify:true,leading:3.5pt,spacing:5pt)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:20pt,weight:"regular")
    show heading.where(level:1):set block(above:12mm,below:14pt)
    show heading.where(level:2):set text(size:13pt)
    show heading.where(level:2):set block(above:12pt,below:10pt)
    show heading.where(level:3):set text(size:11pt)
    show heading.where(level:3):set block(above:10pt,below:8pt)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k)}
    if named {
      if has("dedication") {v(1fr);align(right,s("dedication"));v(2fr);pagebreak(weak:true)}
      sec("acknowledgements",tr([Dankwoord],[Acknowledgements]))
      sec("preface",tr([Voorwoord],[Preface]))
    }
    sec("abstract",tr([Samenvatting],[Abstract]))
    sec("summary-nl",[Nederlandse samenvatting])
    sec("summary-en",[English Summary])
    sec("abbreviations",tr([Afkortingen],[Abbreviations]))
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3)
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",number-align:center)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(justify:false,leading:3pt)
    show figure:set block(above:9pt,below:9pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {
      set par(spacing:10.5pt)
      show table.cell: set par(spacing:5pt)
      show figure.caption: set par(spacing:5pt)
      show footnote.entry: set par(spacing:5pt)
      s("body")
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referenties],[References]))
      render-bib(s("bibliography"),size:10pt,leading:3.5pt,entry-spacing:4pt,hanging-indent:5mm)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:10.5pt)
        show table.cell: set par(spacing:5pt)
        show figure.caption: set par(spacing:5pt)
        show footnote.entry: set par(spacing:5pt)
        s("appendix")
      }
    }
    if named {
      sec("publications",tr([Publicaties],[Publications]))
      sec("vita",[Curriculum vitae])
      sec("funding",tr([Financiering],[Funding]))
    }
    if print {
      pagebreak(weak:true)
      set page(numbering:none,header:none,footer:none)
      v(1fr)
      pagebreak()
      v(1fr)
    }
  }
}
