#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let phd=get("document_kind")=="dissertation"
  let kind=if phd{"Dissertation"}else{"Thesis"}
  let named=not meta.is_blind
  let person(k)=if named{get(k)}else{""}
  let members=person("committee").split(";").map(str.trim).filter(has)
  let leftmargin=if get("binding")=="print"{1.5in}else{1in}
  let margin=(left:leftmargin,right:1in,top:1in,bottom:1in)
  let pitch=27.6pt
  let gap=15.6pt
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  set page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:31.2pt,below:gap,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:gap)
  let folio(n)=context align(center,move(dx:-(leftmargin - 1in)/2,counter(page).display(n)))
  let front(t,b,listed:true)={next();show heading:set block(width:100%,above:0pt,below:gap,sticky:true);heading(level:1,numbering:none,outlined:listed,t);b}
  let chapter-style(h,roman:false)={next();block(width:100%,above:0pt,below:gap,sticky:true,align(center,{
    if roman{[CHAPTER #numbering("I",counter(heading).at(h.location()).first())]}else{[Chapter #counter(heading).at(h.location()).first(): #h.body]}
    if roman{parbreak();upper(h.body)}
  }))}
  let appendix(app)={counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):h=>{next();block(width:100%,above:0pt,below:gap,sticky:true,align(center,[
    Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body
  ]))};if not nodes(app).any(root){heading(level:1,[Supplementary material])};app}
  let refs()={
    if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:gap)}else{at("bib_manual")}
  }

  let work=("body","abstract","acknowledgements","dedication","preface","appendix","bibliography","bib_manual","endnotes","glossary").any(k=>has(at(k)))
  let font=if get("font_choice")=="arial"{("Arial",)+latin-sans}else if get("font_choice")=="bookman"{("Bookman",)+latin-serif}else{("Times New Roman",)+latin-serif}
  set text(font:font)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    v(28pt)
    meta.title
    v(1fr)
    [A #kind]
    parbreak()
    [Presented to]
    parbreak()
    [the Faculty of the Graduate School]
    parbreak()
    [of Millersville University of Pennsylvania]
    v(1fr)
    [In Partial Fulfillment]
    parbreak()
    [of the Requirements for the Degree]
    if has(get("degree")){parbreak();[of #get("degree")]}
    v(1fr)
    if has(name){[By #name];parbreak()}
    if named and has(name) and has(get("copyright_year")){[© #get("copyright_year") #name];parbreak()}
    if has(get("date")){get("date")}
    v(48pt)
  }))
  if work{
    next()
    counter(page).update(2)
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    // Sample sections: approval immediately after title, abstract following approval.
    {
      show heading:set block(width:100%,above:0pt,below:0pt)
      show heading.where(level:1):h=>[]
      heading(level:1,numbering:none,outlined:true,[Approval Page])
      v(68pt)
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      align(center,block(width:100%,{
        [This #kind#if has(get("degree")){[ for the #get("degree") Degree]}#if has(name){[ by]}]
        if has(name){parbreak();name}
        parbreak()
        [has been approved on behalf of the]
        parbreak()
        [Graduate School by]
      }))
      if named{
        v(52pt)
        [#kind Committee:]
        let signature(n,r)=block(width:100%,{
          set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
          v(18pt)
          if has(n){n;parbreak()}
          line(length:3in,stroke:.5pt)
          r
        })
        signature(person("advisor"),if phd{[Committee Chair]}else{[Research Advisor]})
        for n in members{signature(n,[Committee Member])}
        v(1fr)
        align(right,block(width:2.5in,{if has(get("approval_date")){get("approval_date");parbreak()};line(length:100%,stroke:.5pt);[Date]}))
        text(size:10pt,[Signatures are on file in the Office of Graduate Studies and Adult Learning.])
      }
    }
    if has(at("abstract")){
      next()
      show heading:set block(width:100%,above:0pt,below:gap,sticky:true)
      heading(level:1,numbering:none,outlined:true,[ABSTRACT OF THE #upper(kind)])
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap)
        meta.title
        if has(name){parbreak();[By];parbreak();name}
        parbreak()
        [Millersville University#if has(get("date")){[, #get("date").split(" ").last()]}]
        parbreak()
        [Millersville, Pennsylvania]
        if has(person("advisor")){parbreak();[Directed by #person("advisor")]}
      }))
      v(24pt)
      at("abstract")
      if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
      if named and has(name){v(1fr);set par(first-line-indent:0pt);[Signature of Investigator #box(width:2.1in,line(length:100%,stroke:.5pt)) #h(10pt) Date #box(width:1in,line(length:100%,stroke:.5pt))]}
    }
    if named and has(at("dedication")){front([Dedication],at("dedication"))}
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("preface")){front([Preface],at("preface"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(first-line-indent:0pt,leading:2pt,spacing:gap)
        show outline.entry.where(level:1):e=>block(width:100%,above:gap,below:0pt,link(e.element.location(),e.indented(
          if e.element.numbering!=none and e.element.supplement==[Chapter]{[Chapter #counter(heading).at(e.element.location()).first(): ]}
          else if e.element.numbering!=none and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
          else{e.prefix()},
          [#e.body() #box(width:1fr,e.fill) #e.page()]
        )))
        outline(title:none,depth:5,indent:.28in)
      })
    }
    for (t,k) in (([List of Tables],table),([List of Figures],image)){
      context if query(figure.where(kind:k)).len()>0{front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:gap);outline(title:none,target:figure.where(kind:k))})}
    }
    next()
    counter(page).update(1)
    set page(numbering:"1",footer:folio("1"))
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter],outlined:true)
      show heading.where(level:1):h=>chapter-style(h)
      if has(at("introduction")){front([Introduction],at("introduction"))}
      at("body")
    }
    if has(at("endnotes")){front([Endnotes],at("endnotes"))}
    if has(at("appendix")){appendix(at("appendix"))}
    if has(at("glossary")){front([Glossary],at("glossary"))}
    if has(at("bibliography")) or has(at("bib_manual")){front(if has(get("reference_title")){get("reference_title")}else{[References]},refs())}
  }
}
