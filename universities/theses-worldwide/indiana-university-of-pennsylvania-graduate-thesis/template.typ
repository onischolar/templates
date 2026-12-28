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
  let appendix(app)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,above:0pt,below:gap,sticky:true,align(center,{
        [Appendix #numbering("A",counter(heading).at(h.location()).first())]
        parbreak()
        h.body
      }))
    }
    show heading.where(level:2):set heading(supplement:[Section])
    show heading.where(level:3):set heading(supplement:[Section])
    show heading.where(level:4):set heading(supplement:[Section])
    show heading.where(level:5):set heading(supplement:[Section])
    if not nodes(app).any(root){heading(level:1,[Supplementary material])}
    app
  }
  let refs()={
    if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:gap)}else{at("bib_manual")}
  }

  let work=("body","abstract","acknowledgements","appendix","bibliography","bib_manual","endnotes").any(k=>has(at(k)))
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    upper(meta.title)
    v(1fr)
    [A #kind]
    parbreak()
    [Submitted to the Office of Graduate Education and Academic Planning]
    parbreak()
    [in Partial Fulfillment of the]
    parbreak()
    [Requirements for the Degree]
    if has(get("degree")){parbreak();get("degree")}
    v(1fr)
    if has(name){name;parbreak()}
    [Indiana University of Pennsylvania]
    if has(get("date")){parbreak();get("date")}
  }))
  if work{
    next()
    counter(page).update(2)
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    if named and has(get("copyright_year")) and has(name){
      v(1fr)
      align(center,block(width:100%,{set par(first-line-indent:0pt);[© #get("copyright_year") #name];parbreak();[All Rights Reserved]}))
      next()
    }
    {
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      align(center,block(width:100%,{
        [Indiana University of Pennsylvania]
        parbreak()
        [Office of Graduate Education and Academic Planning]
        if has(person("department")){parbreak();person("department")}
        v(32pt)
        [We hereby approve the #lower(kind) of]
        if has(name){parbreak();name}
        if has(get("degree")){parbreak();[Candidate for the degree of #get("degree")]}
      }))
      if named{
        v(22pt)
        let approval(n,role,d)=block(width:100%,{
          set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
          v(12pt)
          grid(columns:(1fr,2fr),gutter:24pt,align:left,
            block(width:100%,{d;line(length:100%,stroke:.5pt)}),
            block(width:100%,{if has(n) and has(get("approval_date")){[Approval on File];parbreak()};line(length:100%,stroke:.5pt)}),
            [],block(width:100%,{if has(n){n;parbreak()};if has(role){role}}))
        })
        approval(person("advisor"),person("advisor_role"),get("approval_date"))
        for n in members{approval(n,"",get("approval_date"))}
        v(26pt)
        [ACCEPTED]
        v(14pt)
        approval(person("college_dean"),[#if has(person("college")){[Dean];linebreak();person("college")}else{[Dean]}],"")
      }
    }
    if has(at("abstract")){
      next()
      {
        set par(first-line-indent:0pt,leading:gap,spacing:gap)
        [Title:#h(15pt,weak:false)#meta.title]
        if has(name){parbreak();[Author:#h(15pt,weak:false)#name]}
        if has(person("advisor")){parbreak();[#kind Chair:#h(15pt,weak:false)#person("advisor")]}
        if members.len()>0{parbreak();[#kind Committee Members:#h(15pt,weak:false)#members.join("; ")]}
      }
      parbreak()
      {
        show figure.where(kind:image):set figure(alt:"Figure omitted from abstract. Move it to the main text.")
        show figure.where(kind:image):_=>[Figure omitted from the abstract in this format. Move it to the main text.]
        show image:_=>[Image omitted from the abstract in this format. Move it to the main text.]
        show cite:it=>[#it [Move this citation to the main text.]]
        show link:it=>if slots.at("bib_entries",default:()).filter(e=>has(e.at("target",default:""))).any(e=>it.dest==label(e.target)){
          [#it.body [Move this citation to the main text.]]
        }else{it}
        at("abstract")
      }
      if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
    }
    if named and has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"),listed:false)}
    if named and has(at("dedication")){front([DEDICATION],at("dedication"),listed:false)}
    let listpage(t,kind,target)={
      next()
      metadata("iup-list-start")
      set page(header:context if not query(metadata.where(value:"iup-list-start")).any(m=>m.location().page()==here().page()){align(left,grid(columns:(1fr,1fr),align:(left,right),kind,[Page]))},header-ascent:12pt)
      show heading:set block(width:100%,above:0pt,below:gap,sticky:true)
      heading(level:1,numbering:none,outlined:false,t)
      grid(columns:(1fr,1fr),align:(left,right),kind,[Page])
      set par(first-line-indent:0pt,leading:2pt,spacing:gap)
      show outline.entry:e=>block(width:100%,above:gap,below:0pt,link(e.element.location(),e.indented(
        if e.element.func()==heading and e.level==1 and e.element.numbering!=none and e.element.supplement==[Chapter]{[#numbering("I",counter(heading).at(e.element.location()).first()) #h(.25in)]}
        else if e.element.func()==heading and e.level==1 and e.element.numbering!=none and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) — ]}
        else{e.prefix()},
        [#if e.element.func()==heading and e.level==1 and e.element.supplement==[Chapter]{upper(e.body())}else{e.body()} #box(width:1fr,e.fill) #e.page()]
      )))
      outline(title:none,target:target,depth:5,indent:.3in)
      next()
      set page(header:none)
    }
    context if query(heading.where(outlined:true)).len()>0{listpage([TABLE OF CONTENTS],[Chapter],heading.where(outlined:true))}
    for (t,k,l) in (([LIST OF TABLES],table,[Table]),([LIST OF FIGURES],image,[Figure])){
      context {
        let target=figure.where(kind:k).after(<iup-body-start>)
        if query(target).len()>0{listpage(t,l,target)}
      }
    }
    next()
    counter(page).update(1)
    set page(numbering:"1",footer:folio("1"))
    [#metadata(none) <iup-body-start>]
    {
      counter(heading).update(0)
      set heading(numbering:"I.1",supplement:[Chapter],outlined:true)
      show heading.where(level:1):set text(weight:"regular")
      show heading.where(level:1):h=>chapter-style(h,roman:true)
      show heading.where(level:2):set heading(numbering:none,supplement:[Section])
      show heading.where(level:3):set heading(numbering:none,supplement:[Section])
      show heading.where(level:4):set heading(numbering:none,supplement:[Section])
      show heading.where(level:5):set heading(numbering:none,supplement:[Section])
      if has(at("introduction")){front([INTRODUCTION],at("introduction"))}
      at("body")
    }
    if has(at("endnotes")){front([ENDNOTES],at("endnotes"))}
    if has(at("bibliography")) or has(at("bib_manual")){front(if has(get("reference_title")){get("reference_title")}else{[REFERENCES]},refs())}
    if has(at("appendix")){appendix(at("appendix"))}
  }
}
