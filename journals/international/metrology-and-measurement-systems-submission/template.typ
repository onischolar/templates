#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:5mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:14pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  set figure(gap:6pt)
  show table:set text(size:10pt)
  show math.equation:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  let pair(label,content)=if has(content) {block(width:100%,[*#label:* #content])}
  let field(label,content)=if has(content) {heading(numbering:none,label);content}
  let author-info()=if named and au.len()>0 {
    let aff=au.map(a=>a.at("affiliation",default:"")).filter(a=>has(a)).dedup()
    block(width:100%,strong(au.map(a=>{
      let af=a.at("affiliation",default:"")
      [#a.name#if has(af){super(str(aff.position(z=>z==af)+1)+")")}]
    }).join(", ")))
    for (i,af) in aff.enumerate() {
      let people=au.filter(a=>a.at("affiliation",default:"")==af)
      block(width:100%,emph([#str(i+1)) #af #people.filter(a=>has(a.at("email",default:""))).map(a=>[ (#if a.at("corresponding",default:false){[✉︎ ]}#a.email)]).join(" ")]))
    }
    for a in au {
      if not has(a.at("affiliation",default:"")) and has(a.at("email",default:"")) {pair(a.name,a.email)}
      if has(a.at("orcid",default:"")) {
        let oid=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
        pair(a.name,link(oid,oid))
      }
    }
    if has(meta.at("corresponding_phone",default:"")) {pair("Correspondence telephone",meta.corresponding_phone)}
    s("author-note")
  }
  let appendix()=if has(s("appendix")) {
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let top=nodes.filter(el=>el.func()==heading and el.at("depth",default:el.at("level",default:1))==1).len()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if top<=1 and ns.pos().len()==1 {[Appendix]} else {[Appendix #numbering("A.1",..ns.pos())]})
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if top<=1 {block(width:100%,sticky:true,[*Appendix*]);h.body} else {h}
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    if top==0 {block(sticky:true,strong[Appendix])}
    s("appendix")
  }
  let flow()={
    if has(s("introduction")) {heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
    s("tables")
    s("figures")
  }
  let funding()=s("funding")
  let conflict()=s("competing-interests")
  set footnote.entry(separator:[]) if mode=="Tables and figures"
  show footnote.entry: e=>context {
    if mode!="Tables and figures" or not query(<az-source-note>).any(m=>m.value==e.note.location()) {e}
  }
  let references()=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    heading(numbering:none,[References])
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    oni-bib-default(mode:"grid",entries:slots.at("bib_entries",default:()),leading:1.8pt,entry-spacing:1.8pt)
  }
  let capture(content, prompt: true) = {
    show figure: f => context {
      if f.kind in (table,image) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering,n) }
        pdf.artifact([#metadata((kind:f.kind,nr:nr,
          body:if p==none {f.body}else{p.body},
          title:if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note}))<az-object>])
        if prompt {
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<az-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
      }
    ])
    if prompt { content } else {
      show selector(text).or(raw).or(quote): none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<az-source-note>]) }
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(content)
    }
  }
  if mode=="Cover letter" {
    block(width:100%,strong(meta.title))
    author-info()
    field("Cover letter",s("cover-letter"))
  } else {
    if mode=="Manuscript" {
      block(width:100%,text(size:10pt,weight:"bold",[METROLOGY AND MEASUREMENT SYSTEMS]))
      block(width:100%,above:27.5pt,below:14pt,{set par(justify:false,first-line-indent:0pt);text(size:12pt,weight:"bold",hyphenate:false,upper(meta.title))})
      author-info()
      if has(s("abstract")) {block(width:100%,text(size:10pt,{strong[Abstract];parbreak();s("abstract")}))}
      if meta.keywords_list.len()>0 {block(width:100%,text(size:10pt,[*Keywords:* #meta.keywords_list.join(", ")]))}
      flow()
      if named {
        field("Acknowledgements",s("acknowledgements"))
        field("Funding",funding())
        field("Author contributions",s("author-contributions"))
        if has(s("cover-letter")) {block[Cover letter is available from Export part → Cover letter.]}
      }
      field("Ethical approval",s("ethics-statement"))
      field("AI declaration",s("ai-declaration"))
      field("Conflict of interest",conflict())
      appendix()
      references()
      if named and has(s("author-biography")) {block(width:100%,text(size:8pt,s("author-biography")))}
    } else {
      capture({flow();appendix()},prompt:false)
    }
    context {
      let all=query(<az-object>).map(x=>x.value)
      let started=false
      
      for p in all {
        let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Fig.]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
        if mode=="Tables and figures" {
          if started or mode not in ("Figures","Tables and figures") {pagebreak(weak:true)}
          started=true
          figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
          if p.note!=none {p.note}
          if p.translated!=none {p.translated}
        } else if mode=="Manuscript" {
          if cap!=none {block(width:100%,cap)}
          if p.note!=none {p.note}
        }
      }
    }
    if mode=="Manuscript" {field("Figure legends",s("figure-legends"))}
  }
}
