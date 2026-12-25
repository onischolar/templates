#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x = meta.at(k,default:"")
    if x == none { "" } else { x }
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(n,e)=if nl { n } else { e }
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let kind=val("degree_mode")
  let shared=kind in ("double","joint")
  let a4=val("paper")=="a4"
  let f=if a4 {1.23} else {1}
  let work=("colophon","dedication","preface","abstract","body","appendix","bibliography","summary-nl","summary-en","additional-summary","lay-summary","acknowledgements","ai-use","vita","publications","index").any(has)
  let people(k,label)={
    let vals=val(k).split(regex(";[ ]*")).filter(x=>x!="")
    if vals.len()>0 {
      block({text(weight:"bold",label); for x in vals {linebreak();x}})
      v(5mm*f)
    }
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[University of Groningen PhD thesis]} else {meta.title},author:names)
  set text(font:latin-serif,size:10.5pt*f,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if a4 {210mm} else {170mm},height:if a4 {297mm} else {240mm},margin:(inside:22mm*f,outside:20mm*f,top:20mm*f,bottom:20mm*f),binding:left,numbering:none)
  set par(justify:true,leading:4.5pt*f,spacing:5.5pt*f)
  show link:set text(fill:black)
  {
    set par(justify:false,leading:2.8pt*f)
    if shared {
      grid(columns:(1fr,1fr),column-gutter:3mm,align:(left,right),
        image("logo-en.png",width:73.8mm,alt:"University of Groningen"),
        if has("partner-logo") {
          {
            show figure:set figure(numbering:none)
            show figure:set align(right)
            show figure.caption:_=>none
            s("partner-logo")
          }
        } else { text(size:9pt*f,val("partner")) }
      )
    } else {
      align(center,if nl {
        image("logo-nl.png",width:86.7mm,alt:"Rijksuniversiteit Groningen")
      } else {
        image("logo-en.png",width:73.8mm,alt:"University of Groningen")
      })
    }
    let cover-nl=nl and not shared
    align(center,{
      v(1fr)
      block(text(size:if shared {17pt*f} else {21pt*f},weight:"bold",meta.title))
      if meta.at("subtitle",default:"") not in ("",none,[]) { block(text(size:13pt*f,meta.subtitle)) }
      v(1fr)
      text(size:14pt*f,weight:"bold",if cover-nl {[Proefschrift]} else {[PhD thesis]})
      v(1fr)
      if cover-nl {
        block([
          ter verkrijging van de graad van doctor aan de\
          Rijksuniversiteit Groningen\
          op gezag van de\
          rector magnificus #val("rector")\
          en volgens besluit van het College voor Promoties.
        ])
      } else if kind=="joint" {
        block([
          to obtain the joint degree of PhD of the\
          University of Groningen#if val("partner")!="" [ and #val("partner") ]\
          on the authority of the\
          Rector Magnificus of the University of Groningen\
          #val("rector")\
          #val("partner_representative")\
          and in accordance with\
          the decision by the College of Deans of the University of Groningen.
        ])
      } else {
        block([
          to obtain the degree of PhD #if kind=="double" [at the] else [of the]\
          University of Groningen\
          on the authority of the\
          Rector Magnificus #val("rector")\
          and in accordance with\
          the decision by the College of Deans.
        ])
        if kind=="double" {
          v(3mm*f)
          block([
            and\
            to obtain the degree of PhD at the\
            #val("partner")\
            on the authority of the\
            #val("partner_representative")\
            and in accordance with\
            the decision by #val("partner_board").
          ])
          v(3mm*f)
          block([Double PhD degree])
        }
      }
      v(1fr)
      block(if cover-nl {[De openbare verdediging zal plaatsvinden op]} else {[This thesis will be defended in public on]})
      if val("defence")!="" { block(val("defence")) }
      v(1fr)
      if names.len()>0 {
        block(if cover-nl {[door]} else {[by]})
        v(2mm*f)
        text(size:13pt*f,weight:"bold",names.join(", "))
      }
      if named and val("birthdate")!="" { linebreak();if cover-nl {[geboren op #val("birthdate")]} else {[born on #val("birthdate")]} }
      if named and val("birthplace")!="" { linebreak();val("birthplace") }
      v(4mm*f)
    })
  }
  if work {
    pagebreak(weak:true)
    if named and (val("supervisor")!="" or val("cosupervisor")!="" or val("committee")!="") {
      {
        set par(justify:false,leading:3pt*f)
        people("supervisor",if nl and not shared {[Promotor(en)]} else {[Supervisor(s)]})
        people("cosupervisor",if nl and not shared {[Copromotor(en)]} else {[Co-supervisor(s)]})
        people("committee",if nl and not shared {[Beoordelingscommissie]} else {[Assessment Committee]})
      }
      pagebreak(weak:true)
    }
    if has("colophon") or val("copyright_holder")!="" or val("year")!="" {
      {
        v(1fr)
        if has("colophon") {s("colophon")}
        if named and val("copyright_holder")!="" {block([© #val("year") #val("copyright_holder")])}
        block([#tr([Plaats van uitgave:], [Place of publication:]) Groningen])
        block([#tr([Uitgever:], [Publisher:]) #if val("publisher")!="" {val("publisher")} else {tr([Rijksuniversiteit Groningen],[University of Groningen])}])
        if val("year")!="" {block([#tr([Jaar van uitgave:], [Year of publication:]) #val("year")])}
      }
      pagebreak(weak:true)
    }
    if named and has("dedication") {v(1fr);align(right,s("dedication"));v(2fr);pagebreak(weak:true)}
    set page(numbering:"1",footer:context align(if calc.odd(here().page()) { right } else {left},counter(page).display()))
    set par(spacing:10.5pt*f)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:17pt*f)
    show heading.where(level:1):set block(above:0pt,below:14pt*f)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show heading.where(level:2):set text(size:12.5pt*f)
    show heading.where(level:2):set block(above:14pt*f,below:12pt*f)
    show heading.where(level:3):set text(size:11pt*f)
    show heading.where(level:3):set block(above:12pt*f,below:10pt*f)
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k)}
    sec("preface",tr([Voorwoord],[Preface]))
    if has("abstract") {
      heading(level:1,numbering:none,tr([Samenvatting],[Abstract]))
      s("abstract")
      if meta.keywords_list.len()>0 {block([*#tr([Trefwoorden:],[Keywords:])* #meta.keywords_list.join(", ")])}
    }
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3)
    }
    if has("body") or has("appendix") {
      set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt*f)
      show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:9pt*f)
      show figure.caption:set par(justify:false,leading:3pt*f)
      show figure:set block(above:10pt*f,below:10pt*f)
      set table(inset:4pt*f,align:left+top)
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
      if has("body") {s("body")}
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        s("appendix")
      }
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literatuur],[References]))
      render-bib(s("bibliography"),size:10.5pt*f,leading:4.5pt*f,entry-spacing:5pt*f,hanging-indent:5mm*f)
    }
    sec("summary-nl",[Nederlandse samenvatting])
    sec("summary-en",[Summary])
    sec("additional-summary",tr([Aanvullende samenvatting],[Additional Summary]))
    sec("lay-summary",tr([Publiekssamenvatting],[Lay Summary]))
    if named {
      sec("acknowledgements",tr([Dankwoord],[Acknowledgements]))
      sec("ai-use",tr([Verantwoording AI-gebruik],[Statement on use of AI tools]))
      sec("vita",[Curriculum vitae])
      sec("publications",tr([Publicaties],[Publications]))
    }
    sec("index",[Index])
  }
}
