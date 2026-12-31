#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let val(k) = {
    let x=meta.at(k,default:"")
    if x==none {""} else {str(x)}
  }
  let fi=val("language")=="fi" or (val("language")=="" and str(meta.at("lang",default:"en")).starts-with("fi"))
  let tr(f,e,l:fi)=if l {f} else {e}
  let master=val("degree")=="master"
  let deg(l:fi) = if l {[Opinnäytetyö]} else if master {[Master's thesis]} else {[Bachelor's thesis]}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let title=meta.at("title",default:"")
  let work=("abstract","abstract-en","abstract-fi","ai-disclosure","abbreviations","acknowledgements","body","bibliography","appendix").any(has)
  let margin=(top:20mm,right:20mm,bottom:20mm,left:40mm)
  let purple=rgb("#4e148c")
  show: oni-academic-defaults.with(quote-inset:(left:23mm))
  set document(title:if title in (none,"",[]){deg()} else {title},author:names)
  set page(paper:"a4",margin:(top:20mm,right:20mm,bottom:if fi {44mm} else {32mm},left:30mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if fi {"fi"} else {"en"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:8.7pt,spacing:29.4pt,first-line-indent:0pt)
  {
    set par(justify:false,leading:4pt,spacing:0pt)
    v(1fr)
    block(width:100%,above:0pt,below:1pt,text(size:26pt,weight:"bold",fill:purple,title))
    if val("subtitle")!="" {block(width:100%,above:0pt,below:0pt,text(size:16pt,fill:purple,val("subtitle")))}
    v(45pt)
    if names.len()>0 {
      {set par(leading:10pt,spacing:0pt);text(size:14pt,names.join(linebreak()))}
      parbreak()
      v(45pt)
    }
    upper(deg())
    if val("date")!="" {linebreak();val("date")}
    if val("programme")!="" or val("option")!="" {v(14pt)}
    if val("programme")!="" {val("programme")}
    if val("option")!="" {linebreak();val("option")}
  }
  if work {
    pagebreak(weak:true)
    set page(margin:margin,numbering:none)
    // The initial pages count but are not printed with page numbers.
    let abstract-page(k,is-fi,primary:false)=if has(k) {
      set text(lang:if is-fi {"fi"} else {"en"})
      set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      text(weight:"bold",tr([TIIVISTELMÄ],[ABSTRACT],l:is-fi))
      v(12pt)
      [Tampereen ammattikorkeakoulu]
      if not is-fi {linebreak();[Tampere University of Applied Sciences]}
      let prog=if primary or val("programme_"+(if is-fi {"fi"} else {"en"}))=="" {val("programme")} else {val("programme_"+(if is-fi {"fi"} else {"en"}))}
      if prog!="" {linebreak();prog}
      if val("option")!="" {linebreak();val("option")}
      v(13.8pt)
      if names.len()>0 {
        let entered=val("author_form")
        upper(if entered!="" {entered} else {names.join(" & ")})
        [:]
        linebreak()
      }
      let alt-title=val("title_"+(if is-fi {"fi"} else {"en"}))
      if primary or alt-title=="" {title} else {alt-title}
      if val("subtitle")!="" {linebreak();val("subtitle")}
      v(13.8pt)
      let pc=val("page_count")
      if pc!="" {pc} else {
        [#deg(l:is-fi) #context counter(page).final().first() #tr([sivua],[pages],l:is-fi)]
        if val("appendix_pages")!="" {[#tr([, joista liitteitä],[, appendices],l:is-fi) #val("appendix_pages") #tr([sivua],[pages],l:is-fi)]}
      }
      if val("date")!="" {linebreak();val("date")}
      v(6pt)
      line(length:100%,stroke:.5pt)
      v(12pt)
      {
        set par(justify:true,leading:1.8pt,spacing:15.6pt)
        s(k)
      }
      v(1fr)
      line(length:100%,stroke:.5pt)
      v(7pt)
      let keys=if primary {meta.keywords} else {val("keywords_"+(if is-fi {"fi"} else {"en"}))}
      if keys not in (none,"",[],[ ]) {[#tr([Asiasanat:],[Key words:],l:is-fi) #keys]}
      pagebreak(weak:true)
    }
    abstract-page("abstract",fi,primary:true)
    if fi {abstract-page("abstract-en",false)} else {abstract-page("abstract-fi",true)}
    if not has("abstract") {if fi {abstract-page("abstract-fi",true,primary:true)} else {abstract-page("abstract-en",false,primary:true)}}
    let plain-header = context align(right,counter(page).display("1"))
    set page(numbering:"1",number-align:right,header:plain-header,footer:none,header-ascent:33%)
    set heading(numbering:"1.1",supplement:tr([Luku],[Section]))
    show heading:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:29.4pt,below:29.4pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:50.1pt)
    let unnumbered(h,listed:false)=heading(level:1,numbering:none,outlined:listed,h)
    if has("body") or (val("ai_use")!="" and val("ai_use")!="unspecified") or has("ai-disclosure") {
      {
        set par(leading:8.7pt,spacing:29.4pt,justify:false)
        unnumbered(tr([TEKOÄLYN KÄYTTÖ OPINNÄYTTEESSÄ],[USE OF AI IN THESIS]))
        tr([Opinnäytteessäni on käytetty tekoälysovelluksia:],[I have used AI tools in my thesis:])
        let boxmark(selected)=box(width:10pt,height:10pt,stroke:.7pt,inset:0pt,align(center+horizon,if selected {[×]}else{[]}))
        let choose=val("ai_use")
        block(inset:(left:36pt),{
          set par(spacing:6pt)
          [#boxmark(choose=="no") #h(6pt) #tr([Ei],[No])]
          linebreak()
          [#boxmark(choose=="yes") #h(6pt) #tr([Kyllä],[Yes])]
        })
        if has("ai-disclosure") {s("ai-disclosure")}
      }
      pagebreak(weak:true)
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      unnumbered(tr([SISÄLLYS],[CONTENTS]))
      show outline.entry:set text(weight:"regular")
      show outline.entry:set block(above:0pt,below:6.8pt)
      show outline.entry.where(level:1): e=> if e.element.numbering=="1.1" {upper(e)} else {e}
      outline(title:none,depth:3,indent:17pt)
      pagebreak(weak:true)
    }
    if named and has("acknowledgements") {
      unnumbered(tr([KIITOKSET],[ACKNOWLEDGEMENTS]))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    if has("abbreviations") {
      unnumbered(tr([LYHENTEET JA TERMIT],[ABBREVIATIONS AND TERMS]))
      s("abbreviations")
      pagebreak(weak:true)
    }
    set figure(gap:5pt,numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
    set figure.caption(separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:12pt,weight:"regular")
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,leading:1.8pt,spacing:1.8pt)
    show figure:set block(above:20.7pt,below:20.7pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:12pt)
    show footnote.entry:set text(size:10pt)
    show quote.where(block:true):set block(above:20.7pt,below:20.7pt)
    show quote.where(block:true):set par(leading:1.8pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {
      show heading.where(level:1): it=>{pagebreak(weak:true);upper(it)}
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      unnumbered(tr([LÄHTEET],[REFERENCES]),listed:true)
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      // Physical marker positions drive additional appendix folios.
      let app-info() = context {
        let marks=query(<tamk-app-start>).map(m=>m.location().page())
        let finish=query(<tamk-app-end>).first(default:none)
        let pg=here().page()
        let i=marks.enumerate().filter(pair=>pair.last() <= pg).last(default:none)
        if i!=none and finish!=none {
          let first=i.last()
          let last=if i.first() + 1 < marks.len() {marks.at(i.first()+1) - 1} else {finish.location().page()}
          let len=last - first + 1
          if len>1 {
            [#(pg - first + 1) (#len)]
          }
        }
      }
      set page(header:context grid(columns:(1fr,auto),gutter:15pt,align:right,app-info(),counter(page).display("1")),
               footer:context {
                 let starts=query(<tamk-app-start>).map(m=>m.location().page())
                 let finish=query(<tamk-app-end>).first(default:none)
                 let pg=here().page()
                 let i=starts.position(x=>x==pg)
                 if i!=none and finish!=none {
                   let end=if i + 1 < starts.len() {starts.at(i+1) - 1} else {finish.location().page()}
                   if end>pg {align(right,tr([(jatkuu)],[(continues)]))}
                 }
               })
      unnumbered(tr([LIITTEET],[APPENDICES]),listed:true)
      counter(heading).update(0)
      set heading(numbering:(..nums)=>{
        let ns=nums.pos()
        if ns.len()==1 { [#tr([Liite],[Appendix]) #(ns.first()).] }
        else {numbering("1.1",..ns)}
      },supplement:tr([Liite],[Appendix]))
      show heading.where(level:1):set text(weight:"regular")
      show heading.where(level:1):set block(above:20.7pt,below:20.7pt)
      show heading.where(level:1): h=> {
        context if counter(heading).get().first()>1 {pagebreak(weak:true)}
        [#metadata(none) <tamk-app-start>]
        h
      }
      s("appendix")
      [#metadata(none) <tamk-app-end>]
    }
  }
}
