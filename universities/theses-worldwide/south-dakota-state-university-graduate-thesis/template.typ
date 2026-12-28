#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"dissertation"}else{"thesis"}
  let font=if get("body_font",d:"arial")=="aptos"{("Aptos",)+latin-sans}else if get("body_font",d:"arial")=="calibri"{("Calibri",)+latin-sans}else{("Arial",)+latin-sans}
  let sz=12pt
  let lead=sz*1.3
  let single=.15*sz
  let covers=false
  let sn=get("section_numbering",d:"yes")=="yes"
  let chapter=get("chapter_mode",d:"chapter")=="chapter"
  let year=get("graduation").split(" ").last()
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=1in
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<sdsu-body-start>).first(default:none)}else{query(<sdsu-front-start>).first(default:none)}
    if start!=none{align(right,text(size:sz,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2})))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    v(48pt)
    meta.title
    if has(name){v(24pt);name}
    v(1fr)
    [A #kind submitted in partial fulfillment of the requirements for the]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("program")){linebreak();[Major in #get("program")]}
    if has(get("specialization")){linebreak();[Specialization in #get("specialization")]}
    linebreak()
    [South Dakota State University]
    if has(year){linebreak();year}
    v(48pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",header:foot("i"),header-ascent:25pt)
    counter(page).update(2)
    [#metadata(none) <sdsu-front-start>]
    // Official instructions permit an empty second page; Graduate School inserts signed DocuSign.
    if has(at("acceptance")){at("acceptance")}else{box(height:1pt,width:1pt)}
    pagebreak()
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(weight:"bold",size:sz)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:get("body_justify",d:"left")=="justify")
    if not meta.is_blind and has(at("dedication")){
      align(center+horizon,block(width:100%,{set par(first-line-indent:0pt);align(center,at("dedication"))}))
      pagebreak(weak:true)
    }
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"),outlined:false)}
    major([Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[#{if chapter{[Chapter ]}else{[]}}#numbering("1",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:sz)
    },outlined:false)
    if has(at("symbols")) or has(at("abbreviations")){
      major([Abbreviations],{
        set par(first-line-indent:0pt)
        set table(stroke:none,align:left+top)
        show table:set block(width:100%)
        for k in ("symbols","abbreviations"){if has(at(k)){at(k);parbreak()}}
      })
    }
    for (k,n) in ((image,[List of Figures]),(table,[List of Tables])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("abstract")){
      major([Abstract],{
        align(center,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          meta.title
          if has(name){linebreak();name}
          if has(year){linebreak();year}
        })
        at("abstract")
      })
    }
    pagebreak(weak:true)
    set page(numbering:"1",header:foot("1"))
    counter(page).update(1)
    [#metadata(none) <sdsu-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:get("body_justify",d:"left")=="justify")
    set heading(numbering:if sn{"1.1"}else{none})
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:if chapter{[Chapter]}else{[Section]},numbering:if sn or chapter{"1"}else{none})
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
       #if chapter{[Chapter #context counter(heading).display("1"): ]}else if sn{[#context counter(heading).display("1") ]}#it.body
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(style:"normal",weight:"bold")
    show heading.where(level:5):set text(style:"italic",weight:"regular")
    show heading.where(level:6):set text(style:"normal",weight:"regular")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",d:"top")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table or get("figure_caption",d:"top")=="top",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[#strong[#it.supplement #context it.counter.display(it.numbering)] #linebreak() #emph(it.body)])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if chapter and is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if sn{"A.1"}else{none})
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>{
        let title=align(center,[Appendix #context counter(heading).display("A"): #it.body])
        if covers{align(center+horizon,title);pagebreak(weak:true)}
        else{block(width:100%,above:0pt,below:lead,sticky:true,title)}
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    for (k,n) in (("vita",[Curriculum Vitae]),("index",[Index]),("glossary",[Glossary])){
      if has(at(k)){major(n,at(k))}
    }
  }
}
