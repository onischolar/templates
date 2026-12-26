#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "sv" { "abstract-sv" } else { "abstract-en" }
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

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"",[])
  let sv=meta.at("lang_code", default: "en") == "sv"
  let tr(a,b)=if sv {a}else{b}
  let plain=val("headings")=="plain"
  let continued=val("pagination") in ("template",none,"")
  let hidden=val("pagination")=="reset-hidden"
  let duplex=val("print_mode")=="duplex"
  let bachelor=val("degree")=="bachelor"
  let degree=if bachelor {tr([Kandidatuppsats],[Bachelor’s thesis])}else{tr([Masteruppsats],[Master’s thesis])}
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))}else{()}
  let title=meta.title
  let work=("abstract","abstract-en","abstract-sv","acknowledgements","body","bibliography","appendix").any(has)
  let label=tr([Linköpings universitet],[Linköping University])
  let front-footer=context {
    let here-page=here().page()
    let starts=query(metadata.where(value:"liu-front-start"))
    let ends=query(metadata.where(value:"liu-front-end"))
    if not duplex or starts.zip(ends).any(pair=>pair.first().location().page()<=here-page and here-page<=pair.last().location().page()){
      align(if plain{center}else{left},text(size:10pt,counter(page).display()))
    }
  }
  show:oni-academic-defaults
  set document(title:if title in (none,[],""){degree}else{title},author:names)
  set page(paper:"a4",margin:(top:13mm,bottom:20mm,left:20mm,right:25mm),numbering:if continued {"1"}else{none},
    footer:if continued {context align(if plain {center}else{left},text(size:10pt,counter(page).display()))}else{none})
  set text(font:("Georgia",)+latin-serif,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:4pt,spacing:4pt,first-line-indent:0pt)
  {
    set text(size:10pt)
    set par(leading:3.65pt,spacing:3.65pt)
    align(right,{
      block([#label #(if filled("department"){[ | #val("department")]}else{[]})])
      block([#degree #(if filled("credits"){[, #val("credits") #tr([hp],[ECTS])]}else{[]}) #(if filled("programme"){[ | #val("programme")]}else{[]})])
      if filled("semester") or filled("isrn"){
        block(((if filled("semester"){([#val("semester")],)}else{()})+(if filled("isrn"){([#val("isrn")],)}else{()})).join(" | "))
      }
    })
    v(47mm)
    block(inset:(left:30mm),width:100%,{
      set text(font:("Arial",)+latin-sans)
      set par(leading:4pt,spacing:4pt)
      text(size:26pt,title)
      if filled("subtitle"){block(above:6pt,text(size:18pt,val("subtitle")))}
      v(30mm)
      for name in names {block(text(size:14pt,name))}
      v(24mm)
      if not meta.is_blind and filled("supervisor"){block([#tr([Handledare:],[Tutor:]) #val("supervisor")])}
      if not meta.is_blind and filled("examiner"){block([#tr([Examinator:],[Examiner:]) #val("examiner")])}
    })
    v(1fr)
    if has("cover-logo") and not meta.is_blind {
      show figure:set figure(numbering:none,outlined:false)
      show figure:set block(above:0pt,below:0pt)
      show figure.caption:_=>none
      block(width:60mm,s("cover-logo"))
    }else{text(font:("Arial",)+latin-sans,size:16pt,weight:"bold",label)}
  }
  if work{
    pagebreak(weak:true)
    set page(margin:(top:25mm,bottom:25mm,left:if plain{25mm}else{20mm},right:25mm),
      numbering:if hidden{none}else{"i"},footer:if hidden{none}else{front-footer})
    set heading(numbering:none)
    show heading:set text(font:("Arial",)+latin-sans,size:18pt,weight:"regular")
    show heading:set block(above:12pt,below:10.5pt,sticky:true)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:11pt,weight:"bold")
    show heading.where(level:4):set text(font:("Georgia",)+latin-serif,size:11pt,weight:"bold")
    show heading.where(level:5):set text(font:("Georgia",)+latin-serif,size:11pt,weight:"regular")
    show heading.where(level:6):set text(font:("Georgia",)+latin-serif,size:11pt,weight:"regular",style:"italic")
    show heading.where(level:7):set text(size:10pt)
    show heading.where(level:8):set text(size:10pt,style:"italic")
    show heading.where(level:9):set text(size:9pt,weight:"bold",style:"italic")
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:12pt,below:6pt,sticky:true)
    let jump(odd:false)=if odd and duplex{pagebreak(to:"odd",weak:true)}else{pagebreak(weak:true)}
    if not meta.is_blind and (filled("year") or filled("licence")){
      metadata("liu-front-start")
      v(1fr)
      if names.len()>0 and filled("year"){block([© #val("year") #names.join(", ")])}
      if filled("licence"){block([#val("licence")])}
      v(22mm)
      metadata("liu-front-end")
      jump(odd:true)
    }
    let abstract-page(k,l)=if has(k){
      metadata("liu-front-start")
      set text(lang:if l{"sv"}else{"en"})
      heading(level:1,numbering:none,outlined:false,if l{[Sammanfattning]}else{[Abstract]})
      s(k)
      if k=="abstract" and has(if l{"abstract-sv"}else{"abstract-en"}){s(if l{"abstract-sv"}else{"abstract-en"})}
      if meta.keywords not in (none,"",[]){block(above:6pt,[#strong(if l{[Nyckelord:]}else{[Keywords:]}) #meta.keywords])}
      metadata("liu-front-end")
      jump(odd:true)
    }
    abstract-page("abstract",sv)
    if sv{abstract-page("abstract-en",false)}else{abstract-page("abstract-sv",true)}
    if not has("abstract"){abstract-page(if sv{"abstract-sv"}else{"abstract-en"},sv)}
    if has("acknowledgements") and not meta.is_blind{
      metadata("liu-front-start")
      heading(level:1,numbering:none,outlined:false,tr([Förord],[Acknowledgement]))
      s("acknowledgements")
      metadata("liu-front-end")
      jump(odd:true)
    }
    set page(numbering:if hidden{none}else if continued and plain{"1"}else{"i"},
      footer:if hidden{none}else{front-footer})
    context if has("body") and query(heading.where(outlined:true)).len()>0{
      metadata("liu-front-start")
      heading(level:1,numbering:none,outlined:false,tr([Innehållsförteckning],[Table of Contents]))
      {
        show outline.entry:set text(weight:if plain{"bold"}else{"regular"})
        outline(title:none,depth:3)
      }
      if val("lists") in ("figures","both"){
        heading(level:2,numbering:none,outlined:false,tr([Figurer],[Figures]))
        outline(title:none,target:figure.where(kind:image))
      }
      if val("lists") in ("tables","both"){
        heading(level:2,numbering:none,outlined:false,tr([Tabeller],[Tables]))
        outline(title:none,target:figure.where(kind:table))
      }
      metadata("liu-front-end")
      jump()
    }
    set page(margin:25mm,numbering:"1",footer:context align(if plain{center}else{left},text(size:10pt,counter(page).display())))
    if not continued {counter(page).update(1)}
    set heading(numbering:if plain{none}else{"1.1."},supplement:tr([Avsnitt],[Section]))
    set par(leading:4pt,spacing:4pt,first-line-indent:1em,justify:false)
    set figure(gap:6.5pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(leading:3pt,first-line-indent:0pt)
    show figure.where(kind:table):set figure.caption(position:top)
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body"){s("body")}
    if has("bibliography"){
      jump()
      heading(level:1,numbering:none,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:4pt,hanging-indent:15pt)
    }
    if has("appendix"){
      jump()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bilaga],[Appendix]))
      s("appendix")
    }
  }
}
