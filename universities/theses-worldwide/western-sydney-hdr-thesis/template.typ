#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=if m("degree",d:"Doctor of Philosophy")=="Other research degree" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let lead=if m("spacing",d:"1.5")=="2"{12pt}else{6pt}
  let bodyfont=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    v(1fr)
    if has(m("title")){block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(.6fr)
    if names.len()>0{names.join(", ")}
    v(.5fr)
    [A thesis submitted for the degree of]
    parbreak()
    degree
    v(.5fr)
    [Western Sydney University]
    if has(m("submission_date")){parbreak();str(m("submission_date"))}
    v(1fr)
  })
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body,listed:true)=if has(body){fresh();front-title(x,listed:listed);body}
  if named{
    if has(s("dedication")){fresh();align(center+horizon,s("dedication"))}
    front([Acknowledgements],s("acknowledgements"),listed:false)
    if names.len()>0 and (has(s("body")) or has(s("abstract"))){
      fresh()
      front-title([Statement of Authentication],listed:false)
      align(center,{
        [The work presented in this thesis is, to the best of my knowledge and belief, original except as acknowledged in the text. I hereby declare that I have not submitted this material, either in full or in part, for a degree at this or any other institution.]
        v(2em)
        if has(s("authentication-signature")){
          show image:set image(alt:"Author supplied electronic signature")
          show figure.where(kind:image):set figure(numbering:none,outlined:false)
          show figure.where(kind:image):it=>it.body
          s("authentication-signature")
        }else{line(length:60mm,stroke:.5pt)}
        parbreak()
        names.join(", ")
        if has(m("signature_date")){parbreak();m("signature_date")}
      })
    }
    front([Declarations],s("declarations"),listed:false)
    front([Authorship Attribution],s("authorship-attribution"),listed:false)
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom,footer-descent:10%)
  if has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(1)}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures and Illustrations])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([Abbreviations],s("abbreviations"))
  front([Abstract],s("abstract"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+6pt)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      counter(footnote).update(0)
      v(25mm)
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it)))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead+10pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:.5in)
    }
    if has(s("background-bibliography")){heading(numbering:none,[Bibliography]);s("background-bibliography")}
    if has(s("glossary")){heading(numbering:none,[Glossary]);s("glossary")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>context {
        fresh()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(footnote).update(0)
        block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.3em) #it.body]))
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
      s("appendix")
    }
    if has(s("index")){heading(numbering:none,[Index]);s("index")}
  }
}
