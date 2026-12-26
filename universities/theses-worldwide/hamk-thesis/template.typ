#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {str(x)}
  }
  let fi=val("language")=="fi"
  let tr(f,e,l:fi)=if l {f} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let title=meta.at("title",default:"")
  let degree(l:fi)=if l {if val("degree_name")!="" {[#val("degree_name") opinnäytetyö]}else if val("degree")=="master" {[YAMK-opinnäytetyö]}else{[Opinnäytetyö]}} else if val("degree")=="master" {[Master's Thesis]} else {[Bachelor's Thesis]}
  let work=("abstract","abstract-en","abstract-fi","acknowledgements","body","bibliography","appendix","equations-list").any(has)
  let school(l:fi)=tr([Hämeen ammattikorkeakoulu],[Häme University of Applied Sciences],l:l)
  show:oni-academic-defaults.with(table-align:left)
  set document(title:if title in (none,"",[]) {degree()}else{title},author:names)
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:20mm,bottom:60mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:if fi {"fi"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:7.9pt,spacing:25.9pt,first-line-indent:0pt)
  align(center,{
    set par(justify:false,leading:7.9pt,spacing:0pt)
    v(30mm)
    // No official logo is included; identify the institution in ordinary text.
    text(size:13pt,weight:"regular",school())
    v(1fr)
    block(width:100%,above:0pt,below:0pt,align(center,text(font:("Arial Rounded MT Bold",)+latin-sans,size:22pt,title)))
    v(52pt)
    if val("subtitle")!="" {block(width:100%,above:0pt,below:0pt,align(center,text(size:16pt,val("subtitle"))))}
    else {v(16pt)}
    v(96pt)
    degree()
    if val("programme")!="" {linebreak();val("programme")}
    if val("term")!="" {linebreak();val("term")}
    if names.len()>0 {linebreak();names.join(linebreak())}
  })
  if work {
    pagebreak(weak:true)
    let front-margin=(left:20mm,right:10mm,top:20mm,bottom:20mm)
    set page(margin:front-margin,numbering:none)
    let abs-page(k,is-fi,primary:false)=if has(k) {
      set text(lang:if is-fi {"fi"}else{"en"})
      set par(justify:false,spacing:0pt,leading:4.1pt)
      grid(columns:(397pt,1fr),align:left+top,
        text(size:10pt,school(l:is-fi)),
        text(weight:"regular",tr([Tiivistelmä],[Abstract],l:is-fi)))
      v(13pt)
      let pr=if primary or val("programme_"+(if is-fi {"fi"}else{"en"}))=="" {val("programme")}else{val("programme_"+(if is-fi {"fi"}else{"en"}))}
      let alt=val("title_"+(if is-fi {"fi"}else{"en"}))
      let atitle=if primary or alt=="" {title}else{alt}
      let row(label,body,last:[])=if body not in (none,"",[],[ ]) {(label,body,last)}else{()}
      let data=row(tr([Koulutus],[DP],l:is-fi),pr)
      if names.len()>0 {data+=row(tr([Tekijä],[Author],l:is-fi),names.join(", "),last:if val("year")!="" {[#tr([Vuosi],[Year],l:is-fi) #val("year")]}else{[]})}
      data+=row(tr([Työn nimi],[Subject],l:is-fi),atitle)
      if named {data+=row(tr([Ohjaaja],[Supervisors],l:is-fi),val("supervisor"))}
      if data.len()>0 {grid(columns:(65pt,1fr,auto),row-gutter:4.1pt,column-gutter:0pt,align:left+top,..data)}
      v(2pt)
      line(length:100%,stroke:.5pt)
      v(14pt)
      {
        set par(leading:4.1pt,spacing:16.1pt)
        s(k)
      }
      let keys=if primary {meta.keywords}else{val("keys_"+(if is-fi {"fi"}else{"en"}))}
      let pages=val("page_count")
      let info=row(tr([Avainsanat],[Keywords],l:is-fi),keys)
      let pc=if pages!="" {pages}else{context {
        let a=query(<hamk-body-start>).first(default:none)
        let b=query(<hamk-body-end>).first(default:none)
        let end=query(<hamk-app-end>).first(default:none)
        if a!=none and b!=none {
          let n=b.location().page() - a.location().page() + 1
          [#n #tr([sivua],[pages],l:is-fi)]
          if end!=none {[ #tr([ja liitteitä],[and appendices],l:is-fi) #(end.location().page() - b.location().page()) #tr([sivua],[pages],l:is-fi)]}
        }
      }}
      if pc!=[] {info+=row(tr([Sivut],[Pages],l:is-fi),pc)}
      if info.len()>0 {v(12pt);grid(columns:(65pt,1fr,auto),row-gutter:4.1pt,align:left+top,..info)}
      pagebreak(weak:true)
    }
    abs-page(if fi {"abstract"}else{"abstract-fi"},true,primary:fi)
    abs-page(if fi {"abstract-en"}else{"abstract"},false,primary:not fi)
    if not has("abstract") {if fi {abs-page("abstract-fi",true,primary:true)}else{abs-page("abstract-en",false,primary:true)}}
    set text(size:11pt)
    set heading(numbering:"1.1",supplement:tr([Luku],[Section]))
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set text(size:11pt,weight:"bold")
    show heading:set block(above:24pt,below:18pt,sticky:true)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:2):set text(size:13pt)
    let front-title(c)=heading(level:1,numbering:none,outlined:false,c)
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      front-title(tr([Sisällys],[Table of Contents]))
      show outline.entry:set text(size:11pt,weight:"regular")
      show outline.entry:set block(above:0pt,below:9.7pt)
      outline(title:none,depth:3,indent:21.3pt)
      let end=query(<hamk-body-end>).first(default:none)
      let until=if end==none {0}else{end.location().page()}
      if query(figure.where(kind:image,outlined:true)).len()>0 {
        front-title(tr([Kuvat],[Figures]))
        outline(title:none,target:figure.where(kind:image,outlined:true))
      }
      if query(figure.where(kind:table,outlined:true)).len()>0 {
        front-title(tr([Taulukot],[Tables]))
        outline(title:none,target:figure.where(kind:table,outlined:true))
      }
      let eqs=query(math.equation.where(block:true)).filter(e=>e.location().page() <= until and e.numbering!=none)
      if has("equations-list") or eqs.len()>0 {
        front-title(tr([Kaavat],[Equations]))
        if has("equations-list") {s("equations-list")}
        else {
          for e in eqs {
            block(width:100%,above:0pt,below:6pt,link(e.location(),[#tr([Kaava],[Equation]) #counter(math.equation).at(e.location()).first() #box(width:1fr,repeat[.]) #counter(page).at(e.location()).first()]))
          }
        }
      }
      let starts=query(<hamk-app-start>)
      if starts.len()>0 {
        front-title(tr([Liitteet],[Appendices]))
        let start=starts.first().location().page()
        let hs=query(heading.where(level:1,outlined:false)).filter(h=>h.location().page()>=start)
        for (i,h) in hs.enumerate() {
          block(width:100%,above:0pt,below:6pt,link(h.location(),[#tr([Liite],[Appendix]) #(i+1). #h.body]))
        }
      }
      pagebreak(weak:true)
    }
    if named and has("acknowledgements") {
      front-title(tr([Kiitokset],[Acknowledgements]))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    if has("body") or has("bibliography") {
      let main-header = context {
        let a=query(<hamk-body-start>).first(default:none)
        let b=query(<hamk-body-end>).first(default:none)
        if a!=none and b!=none {
          let n=here().page() - a.location().page() + 1
          let total=b.location().page() - a.location().page() + 1
          align(right,[#n (#total)])
        }
      }
      set page(margin:(left:43mm,right:10mm,top:20mm,bottom:20mm),numbering:"1",header:main-header,footer:none,header-ascent:33%)
      counter(page).update(1)
      [#metadata(none) <hamk-body-start>]
      // All body paragraphs are indented 23 mm relative to the heading column.
      show heading: h=>move(dx:-23mm,h)
      show heading:set block(above:24pt,below:18pt,sticky:true)
      set par(justify:false,leading:7.9pt,spacing:25.9pt)
      set figure(gap:6pt,numbering:"1")
      show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(separator:[. ])
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:11pt)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show figure.caption:set par(justify:false,leading:4.1pt,spacing:0pt)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);align(left,p.body)}
        else {align(left,p.body);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      show figure:set block(above:18pt,below:18pt)
      set table(align:left+top,inset:4pt)
      show table.cell:set text(size:11pt)
      set math.equation(numbering:"1",number-align:right,supplement:tr([Kaava],[Equation]))
      show math.equation.where(block:true): e=>{
        // Retain the semantic equation and reference label; the school places the number caption above.
        block(width:100%,{
          context align(left,text(font:("Arial",)+latin-sans,size:11pt,[#tr([Kaava],[Equation]) #(counter(math.equation).display("1")).]))
          v(6pt)
          align(left,math.display(e.body))
        })
      }
      show footnote.entry:set text(size:10pt)
      if has("body") {s("body")}
      if has("bibliography") {
        pagebreak(weak:true)
        heading(level:1,numbering:none,tr([Lähteet],[References]))
        move(dx:-23mm,block(width:100%+23mm,render-bib(s("bibliography"),size:11pt,leading:4.1pt,entry-spacing:9pt,hanging-indent:36pt)))
      }
      [#metadata(none) <hamk-body-end>]
    }
    if has("appendix") {
      pagebreak(weak:true)
      let ap-head=context {
        let starts=query(<hamk-app-start>).map(m=>m.location().page())
        let pg=here().page()
        let i=starts.enumerate().filter(p=>p.last() <= pg).last(default:none)
        if i!=none {align(right,[#tr([Liite],[Appendix]) #(i.first()+1) / #(pg - i.last() + 1)])}
      }
      set page(margin:(left:43mm,right:10mm,top:18mm,bottom:20mm),numbering:"1",header:ap-head,footer:none,header-ascent:30%)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Liite],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
      },outlined:false,supplement:tr([Liite],[Appendix]))
      show heading:set text(size:11pt)
      show heading: h=>move(dx:-23mm,h)
      set figure(outlined:false,gap:6pt,numbering:"1")
      show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(separator:[. ])
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:11pt)
      show figure.caption:set align(left)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);align(left,p.body)}
        else {align(left,p.body);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"1",supplement:tr([Kaava],[Equation]))
      show math.equation.where(block:true): e=>{
        block(width:100%,{
          context align(left,text(font:("Arial",)+latin-sans,size:11pt,[#tr([Kaava],[Equation]) #(counter(math.equation).display("1")).]))
          v(6pt)
          align(left,math.display(e.body))
        })
      }
      show heading.where(level:1): h=>{
        context if counter(heading).get().first()>1 {pagebreak(weak:true)}
        [#metadata(none) <hamk-app-start>]
        h
      }
      s("appendix")
      [#metadata(none) <hamk-app-end>]
    }
  }
}
