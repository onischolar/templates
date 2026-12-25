#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let filled(x)=x not in ("",none,[],[ ])
  let has(k)=filled(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(x=>x.name)}else{()}
  let author=names.join(", ")
  let phd=get("degree_type",default:"doctoral")=="doctoral"
  let degree=if phd{"Doctor of Philosophy"}else{get("degree",default:"Master of Science")}
  let program=get("program")
  let year=get("year")
  let person(k)=if named{get(k).split("|").map(str.trim).filter(filled)}else{()}
  let supervisor=person("supervisor")
  let cosupervisor=person("cosupervisor")
  let chair=person("chair")
  let members=if named{get("committee").split("\n").map(str.trim).filter(filled)}else{()}
  let style=get("font_style",default:"times")
  let size=if style=="arial"{10pt}else if style in ("calibri","georgia"){11pt}else{12pt}
  let font=if style=="arial"{("Arial",)+latin-sans}else if style=="calibri"{("Calibri",)+latin-sans}else if style=="georgia"{("Georgia",)+latin-serif}else{latin-serif}
  let single=0.15*size
  let leading=if get("spacing",default:"double")=="single"{single}else{1.3*size}
  let baseline=size+leading
  let top-folio=get("folio",default:"bottom")=="top"
  let copyright=phd and named and get("copyright",default:"off")=="on"
  let bib=has("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("dedication","acknowledgements","abstract","preface","introduction","body","appendix","index").any(has) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  let tight(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  let faculty(label,items)=if items.len()>0{
    set par(leading:single,spacing:0.5*size,first-line-indent:0pt)
    label
    parbreak()
    items.join(parbreak())
  }
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none)
  page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none,{
    align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
      block(width:100%,upper(meta.title))
      set par(leading:0.5*size,spacing:0.5*size,first-line-indent:0pt,justify:false)
      if filled(author){author;linebreak()}
      if phd{[A DISSERTATION]}else{[A THESIS]}
      if filled(program){
        linebreak()
        [in]
        linebreak()
        if phd and filled(get("specialization")){
          get("specialization")
          linebreak()
          [For the Graduate Group in #program]
        }else{program}
      }
      linebreak()
      [Presented to the Faculties of the University of Pennsylvania]
      linebreak()
      [in]
      linebreak()
      [Partial Fulfillment of the Requirements for the]
      linebreak()
      [Degree of #degree]
      if filled(year){linebreak();year}
    })
    if supervisor.len()+cosupervisor.len()+chair.len()+members.len()>0{
      v(leading)
      if phd{
        grid(columns:(1fr,1fr),gutter:18pt,align:left+top,
          faculty([Supervisor of Dissertation],supervisor),
          faculty([Co-Supervisor of Dissertation],cosupervisor))
      }else{faculty([Supervisor of Thesis],supervisor)}
      if chair.len()>0{
        v(leading)
        faculty(if phd{[Graduate Group Chairperson]}else{[Graduate Group Chair]},chair)
      }
      if phd and members.len()>0{
        v(leading)
        set par(leading:single,spacing:0.5*size,first-line-indent:0pt)
        [Dissertation Committee]
        parbreak()
        members.join(parbreak())
      }
    }
  })
  if copyright{
    page(paper:"us-letter",margin:1in,numbering:none,footer:none,header:none,{
      v(2.4in)
      upper(meta.title)
      linebreak()
      [COPYRIGHT]
      if filled(year){linebreak();year}
      if filled(author){linebreak();author}
      if filled(get("license")){v(baseline);get("license")}
    })
  }
  show heading:it=>block(width:100%,above:if it.level==1{leading}else{leading+size},below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(weight:if it.level==1{"regular"}else{"bold"},size:size)
    align(if it.level==1{center}else{left},it)
  })
  let prelim(k,t)=if has(k){title(t);src(k);next()}
  let list-page(t,sel)=context if query(sel).len()>0{
    title(t)
    tight(outline(title:none,target:sel))
    next()
  }
  if substantial{
    let folio-margin=if top-folio{(left:1in,right:1in,top:1in+size+22pt,bottom:1in)}else{(left:1in,right:1in,top:1in,bottom:1in+size+22pt)}
    set page(margin:folio-margin,numbering:"i",header:if top-folio{auto}else{none},footer:if top-folio{none}else{auto},number-align:if top-folio{top+center}else{bottom+center},header-ascent:12pt,footer-descent:12pt)
    counter(page).update(if copyright{3}else{2})
    next()
    if named and has("dedication"){emph(src("dedication"));next()}
    if named{prelim("acknowledgements",[ACKNOWLEDGMENT])}
    if has("abstract"){
      title([ABSTRACT])
      if phd{
        align(center,{
          upper(meta.title)
          if filled(author){linebreak();author}
          if supervisor.len()>0{linebreak();supervisor.first()}
          if cosupervisor.len()>0{linebreak();cosupervisor.first()}
        })
      }
      src("abstract")
      next()
    }
    title([TABLE OF CONTENTS],listed:false)
    {
      show outline.entry: e=>{
        let label=if e.level==1{upper(e.body())}else{e.body()}
        link(e.element.location(),grid(columns:(1fr,auto),gutter:4pt,align:(left+top,right+bottom),block(inset:(left:(e.level - 1)*15pt),[#e.prefix() #label #box(width:1fr,repeat[.])]),e.page()))
      }
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
    }
    next()
    list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    prelim("preface",[PREFACE])
    if has("introduction") or has("body") or has("appendix") or bib or has("index"){
      set page(numbering:"1")
      counter(page).update(1)
      next()
      set par(first-line-indent:(amount:36pt,all:true))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true): it=>tight(it)
      show footnote.entry:it=>tight(text(size:calc.max(8pt,size - 2pt),it))
      set figure(gap:7pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},tight(it)))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[CHAPTER #ns.pos().first():]}else{numbering("1.1",..ns.pos())},supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:leading,below:leading,sticky:true,align(center,text(weight:"regular",upper(it))))
      let flow(c)={
        for x in seq(c){
          if major(x){next()}
          x
        }
      }
      if has("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[INTRODUCTION]}
        flow(src("introduction"))
        next()
      }
      if has("body"){flow(src("body"))}
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[APPENDIX #numbering("A",ns.pos().first()):]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
        show figure:set figure(outlined:false)
        if not seq(src("appendix")).any(major){heading(level:1)[SUPPLEMENTARY MATERIAL]}
        flow(src("appendix"))
      }
      if bib{
        next()
        title([BIBLIOGRAPHY])
        render-bib(src("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("index"){next();title([INDEX]);src("index")}
    }
  }
}
