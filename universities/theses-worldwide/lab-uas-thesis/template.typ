#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let v=meta.at(k,default:"")
    if v==none {""}else{str(v)}
  }
  let fi=val("language")=="fi"
  let tr(f,e,l:fi)=if l {f}else{e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let master=val("degree")=="master"
  let school=tr([LAB-ammattikorkeakoulu],[LAB University of Applied Sciences])
  let degree=if val("degree_name")!="" {val("degree_name")}else{val("programme")}
  let kind(l:fi)=if l {if master {[Opinnäytetyö YAMK]}else{[Opinnäytetyö AMK]}} else if master {[Master's Thesis, UAS]}else{[Thesis, UAS]}
  let body=has("body") or has("bibliography")
  let work=("ai-statement","abstract","abstract-en","abstract-fi","glossary","body","bibliography","appendix").any(has)
  show:oni-academic-defaults.with(table-align:left)
  set document(title:if title in (none,"",[]) {kind()}else{title},author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:if fi {"fi"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:7.95pt,spacing:15.95pt)
  block(width:100%,height:100%,{
    set align(left)
    set par(justify:false,leading:7.6pt,spacing:0pt)
    text(size:12pt,weight:"bold",school)
    v(100mm-12pt)
    text(size:20pt,weight:"bold",title)
    if val("subtitle")!="" {v(6pt);text(size:14pt,weight:"bold",val("subtitle"))}
    v(1fr)
    school
    if degree!="" {linebreak();degree}
    if val("year")!="" {linebreak();val("year")}
    if names.len()>0 {linebreak();names.join(", ")}
    v(27pt)
  })
  if work {
    pagebreak(weak:true)
    let head(content)=heading(level:1,numbering:none,outlined:false,content)
    set heading(numbering:"1.1",supplement:tr([Luku],[Section]))
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set text(weight:"bold")
    show heading:set block(width:100%,above:16pt,below:15pt,sticky:true)
    show heading:set par(justify:false,leading:7pt,first-line-indent:0pt)
    if has("ai-statement") or val("ai_use") in ("yes","no") {
      head(tr([Selvitys tekoälyn käytöstä],[Statement about using AI]))
      if named and val("ai_use")=="no" {
        [#tr([Tämän opinnäytetyön kirjoittaja],[The author of this thesis]), #names.join(", "), #tr([ei ole käyttänyt tekoälytyökaluja opinnäytetyön tekemisessä.],[did not use any AI tools during the preparation of the thesis.])]
      } else if named and val("ai_use")=="yes" {
        [#tr([Tämän opinnäytetyön kirjoittaja],[The author of this thesis]), #names.join(", "), #tr([on käyttänyt tekoälytyökaluja opinnäytetyön tekemisessä.],[used AI tools during the preparation of the thesis.])]
      }
      if has("ai-statement") {s("ai-statement")}
      pagebreak(weak:true)
    }
    let abs(k,lf,primary:false)=if has(k) {
      set text(lang:if lf {"fi"}else{"en"})
      set par(justify:false,leading:2.3pt,spacing:5pt)
      v(38pt)
      grid(columns:(73.33%,1fr),align:left+top,[],text(weight:"bold",tr([Tiivistelmä],[Abstract],l:lf)))
      v(20pt)
      let alt=val("title_"+(if lf {"fi"}else{"en"}))
      let tt=if primary or alt=="" {title}else{alt}
      let f(label,content,strong:false,min:0pt)=block(width:100%,{
        let cell=[#label #if content not in ("",none,[],[ ]) {linebreak();text(weight:if strong {"bold"}else{"regular"},content)}]
        set par(spacing:5pt,leading:2.3pt)
        cell
        context v(calc.max(0pt,min - measure(cell,width:140pt).height))
      })
      let page-count=context {
        let start=query(<lab-body-start>).first(default:none)
        let end=query(<lab-body-end>).first(default:none)
        if start!=none and end!=none {str(end.location().page() - start.location().page()+1)}
      }
      let keys=if primary {meta.keywords}else{val("keys_"+(if lf {"fi"}else{"en"}))}
      grid(columns:(42%,32%,1fr),stroke:.5pt,inset:4pt,align:left+top,
        grid.cell(rowspan:2,f(tr([Tekijä(t)],[Author(s)],l:lf),names.join(", "))),
        f(tr([Julkaisun laji],[Type of publication],l:lf),kind(l:lf),min:26pt),
        grid.cell(rowspan:2,f(tr([Valmistumisaika],[Published in (year)],l:lf),val("year"))),
        f(tr([Sivumäärä],[Number of pages],l:lf),page-count,min:26pt),
        grid.cell(colspan:3,block(width:100%,{
          f(tr([Työn nimi],[Title of the publication],l:lf),tt,strong:true,min:36pt)
          if primary and val("subtitle")!="" {val("subtitle")}
        })),
        grid.cell(colspan:3,f(tr([Tutkinto ja koulutusala],[Degree, Field of Study],l:lf),degree,min:29pt)),
        grid.cell(colspan:3,f(tr([Toimeksiantajaorganisaatio],[Commissioning organization],l:lf),if named {val("partner")}else{""},min:35pt)),
        grid.cell(colspan:3,block(width:100%,height:auto,{
          tr([Tiivistelmä],[Abstract],l:lf)
          v(5pt)
          block(width:100%,height:auto,{s(k)})
          context v(calc.max(0pt,182pt - measure(s(k),width:417pt).height))
        })),
        grid.cell(colspan:3,f(tr([Asiasanat],[Keywords],l:lf),keys,min:40pt)))
      pagebreak(weak:true)
    }
    if fi {
      if has("abstract"){abs("abstract",true,primary:true)}else{abs("abstract-fi",true,primary:true)}
      abs("abstract-en",false)
    }else{
      if has("abstract"){abs("abstract",false,primary:true)}else{abs("abstract-en",false,primary:true)}
      abs("abstract-fi",true)
    }
    context if body and query(heading.where(outlined:true)).len()>0 {
      set par(leading:7.95pt,spacing:0pt)
      block(width:100%,above:0pt,below:12pt,tr([Sisällys],[Contents]))
      show outline.entry:set text(size:11pt,weight:"regular")
      show outline.entry:set block(above:0pt,below:7.95pt)
      outline(title:none,depth:3,indent:11pt)
      if has("appendix") {
        v(15pt)
        let starts=query(<lab-app-start>)
        if starts.len()>0 {
          let start=starts.first().location().page()
          let hs=query(heading.where(level:1,outlined:false)).filter(h=>h.location().page()>=start)
          for (i,h) in hs.enumerate() {
            block(width:100%,above:0pt,below:12pt,link(h.location(),[#tr([Liite],[Appendix]) #(i+1). #h.body]))
          }
        }
      }
      pagebreak(weak:true)
    }
    if has("glossary") {
      head(tr([Käsitteet ja lyhenteet],[Abbreviations and Terms]))
      s("glossary")
      pagebreak(weak:true)
    }
    if body {
      let body-head=context {
        let a=query(<lab-body-start>).first(default:none)
        if a!=none {align(right,str(here().page() - a.location().page() + 1))}
      }
      set page(numbering:"1",header:body-head,footer:none,header-ascent:50%)
      counter(page).update(1)
      [#metadata(none) <lab-body-start>]
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      set figure(numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(position:bottom,separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:11pt)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show figure.caption:set par(justify:false,leading:2.3pt,spacing:0pt)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);align(left,p.body)}
        else {align(left,p.body);v(3pt);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"(1)")
      show quote.where(block:true):set text(style:"italic")
      show quote.where(block:true):set block(inset:(left:10mm))
      if has("body") {s("body")}
      if has("bibliography") {
        pagebreak(weak:true)
        heading(level:1,numbering:none,tr([Lähteet],[References]))
        render-bib(s("bibliography"),size:11pt,leading:7.95pt,entry-spacing:15.95pt,hanging-indent:0pt)
      }
      [#metadata(none) <lab-body-end>]
    }
    if has("appendix") {
      pagebreak(weak:true)
      let app-head=context {
        let starts=query(<lab-app-start>).map(m=>m.location().page())
        let pg=here().page()
        let i=starts.enumerate().filter(p=>p.last()<=pg).last(default:none)
        if i!=none {align(right,str(pg - i.last()+1))}
      }
      set page(numbering:"1",header:app-head,footer:none,header-ascent:50%)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Liite],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
      },outlined:false,supplement:tr([Liite],[Appendix]))
      show heading.where(level:1): h=>{
        context if counter(heading).get().first()>1 {pagebreak(weak:true)}
        [#metadata(none) <lab-app-start>]
        h
      }
      set figure(outlined:false,numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(separator:[. ],position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);align(left,p.body)}
        else {align(left,p.body);v(3pt);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"(1)")
      s("appendix")
    }
  }
}
