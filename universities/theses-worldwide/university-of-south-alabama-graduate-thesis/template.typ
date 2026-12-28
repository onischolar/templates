#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"Dissertation"}else{"Thesis"}
  let chapter-fig=get("figure_numbering")=="chapter"
  let cumulative=get("layout")=="cumulative"
  let top-space=if get("major_top",d:"two")=="two"{1in}else{0pt}
  let top-page=get("page_position")=="top"
  let bare-intro=get("introduction_style")=="unnumbered"
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("symbols"))
    or has(at("abbreviations"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements")) or has(at("vita"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let nodes=if has(at("body")){seq(at("body"))}else{()}
  let chapters=nodes.filter(is-top)
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=app-nodes.filter(is-top).len()
  let committee=get("committee").split("\n").filter(x=>x!="")
  let sign(n,role)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(17pt)
    pdf.artifact(line(length:100%,stroke:.65pt))
    linebreak()
    [#role:#if has(n){[ #n]}]
  })
  let foot(fmt)=context align(center,counter(page).display(fmt))
  let head(fmt)=context align(right,counter(page).display(fmt))
  let margin=(left:1.5in,right:1in,top:1in,bottom:1.25in)
  let trim-caption(c)={
    if c.func()==text{
      let matches=c.text.matches(regex("[.!?] [A-Z]"))
      let m=matches.find(m=>{
        let prefix=c.text.slice(0,m.start)
        let tail=prefix.split(" ").last()
        not (tail in ("Dr","Prof","Fig","Eq","al","e.g","i.e","Mr","Ms"))
      })
      if m!=none{(text(c.text.slice(0,m.start+1)),true)}else{(c,false)}
    }else if c.has("children"){
      let out=()
      let done=false
      for child in c.children{
        if not done{
          let (piece,stop)=trim-caption(child)
          out.push(piece)
          done=stop
        }
      }
      (out.join(),done)
    }else{(c,false)}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:if full{(left:1.5in,right:1in,top:if doc{.55in}else{1in},bottom:.65in)}else{margin},header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let degree=if has(get("degree_name")){get("degree_name")}else{""}
  let submit-text()=[
    Submitted to the Graduate Faculty of the
    #linebreak()
    University of South Alabama
    #linebreak()
    in partial fulfillment of the
    #linebreak()
    requirements for the degree of
  ]
  if full{
    align(center,{
      [THE UNIVERSITY OF SOUTH ALABAMA]
      if has(get("academic_college")){linebreak();upper(get("academic_college"))}
      v(20pt)
      strong(upper(meta.title))
      if has(name){v(12pt);[BY];v(12pt);name}
      v(12pt)
      [A #type-name]
      v(22pt)
      submit-text()
      if has(degree){v(12pt);degree}
      if has(get("major")){v(12pt);[in];v(12pt);get("major")}
      if has(get("graduation")){v(12pt);get("graduation")}
    })
    v(12pt)
    if not meta.is_blind{
      grid(columns:(1fr,auto),[Approved:],[Date:])
      sign(get("advisor"),[Chair of #type-name Committee])
      for m in committee{sign(m,[Committee Member])}
      sign(get("department_chair"),[Chair of Department])
      sign(get("director"),[Director of Graduate Studies])
      sign(get("dean"),[Dean of the Graduate School])
    }
    pagebreak(weak:true)
  }
  set page(margin:margin,numbering:none)
  align(center,{
    v(110pt)
    strong(upper(meta.title))
    v(60pt)
    [A #type-name]
    v(12pt)
    submit-text()
    if has(degree){v(26pt);degree}
    if has(get("major")){v(12pt);[in];v(12pt);get("major")}
    if has(name){v(44pt);[by];linebreak();name}
    if has(get("previous_degrees")){for d in get("previous_degrees").split("\n"){if d!=""{linebreak();d}}}
    if has(get("graduation")){linebreak();get("graduation")}
  })
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:foot("i"),footer-descent:24pt)
    counter(page).update(2)
    if has(get("copyright_notice")){align(center+horizon,get("copyright_notice"));pagebreak(weak:true)}
    if not meta.is_blind and has(at("dedication")){align(center+horizon,at("dedication"));pagebreak(weak:true)}
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      v(top-space)
      {
        show heading:set text(size:12pt,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:41.4pt,sticky:true,align(center,strong(it.body)))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"),outlined:false)}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      align(right,[Page])
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{if app-count>1{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) ]}else{[APPENDIX: ]}}
        else if e.element.numbering==none{[]}
        else if e.level==1{[CHAPTER #numbering("I",counter(heading).at(e.element.location()).first()) ]}
        else{[#e.prefix()]},
        [#if e.level==1 and e.element.supplement!=[Appendix]{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #h(5pt)#e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{major(n,{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          grid(columns:(1fr,auto),if k==table{[Table]}else{[Figure]},[Page])
          show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
            context{
              let loc=e.element.location()
              let h=query(selector(heading.where(level:1)).before(loc)).last(default:none)
              let num=e.element.counter.at(loc).first()
              if h!=none and h.supplement==[Appendix]{
                [#if app-count>1{numbering("A",counter(heading).at(h.location()).first())}else{"A"}#num.]
              }else if chapter-fig and h!=none and h.supplement==[Chapter] and counter(heading).at(h.location()).first()>0{
                [#counter(heading).at(h.location()).first().#num.]
              }else{[#num.]}
            },
            [#trim-caption(e.body()).first() #box(width:1fr,repeat([.],gap:.07em)) #h(5pt)#e.page()]
          )))
          outline(title:none,target:target)
        })}
      }
    }
    if has(at("symbols")){major([LIST OF SYMBOLS],at("symbols"))}
    if has(at("abbreviations")){major([LIST OF ABBREVIATIONS],at("abbreviations"))}
    if has(at("abstract")){major([ABSTRACT],{
      if has(name) or has(get("degree_abbreviation")) or has(get("graduation")){
        {
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          let parts=(if not meta.is_blind{get("abstract_name",d:name)}else{""},get("degree_abbreviation"),"University of South Alabama",get("graduation")).filter(has)
          [#parts.join(", "). #meta.title. #if not meta.is_blind and has(get("advisor")){[ Chair of Committee: #get("advisor").]}]
        }
      }
      at("abstract")
    })}
    pagebreak(weak:true)
    set page(numbering:"1",footer:if top-page{none}else{foot("1")},header:if top-page{head("1")}else{none},header-ascent:27pt)
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:6pt,align(left,[Table #if chapter-fig and counter(heading).get().first()>0{[#counter(heading).get().first().]}#counter(figure.where(kind:table)).display("1") cont.]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"I")
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:41.4pt,sticky:true,align(center,strong[
      #if it.numbering!=none{[CHAPTER #context counter(heading).display("I")];linebreak()}
      #upper(it.body)
    ]))
    show heading.where(level:2):it=>block(width:100%,above:41.4pt,below:lead,sticky:true,align(center,strong(underline[#context counter(heading).display("1.1") #it.body])))
    show heading.where(level:3):it=>block(width:100%,above:41.4pt,below:lead,sticky:true,align(center,strong[#context counter(heading).display("1.1") #it.body]))
    show heading.where(level:4):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong[#context counter(heading).display("1.1") #it.body.]))
    show heading.where(level:5):set text(weight:"bold")
    show heading.where(level:6):set text(size:12pt,weight:"regular")
    set figure(numbering:if chapter-fig{n=>[#if counter(heading).get().first()>0{[#counter(heading).get().first().]}#n]}else{"1"},gap:13.8pt)
    show figure:set block(above:41.4pt,below:41.4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set figure.caption(separator:[. ])
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
    let reset-objects()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
    }
    counter(heading).update(0)
    if has(at("body")){
      let seen=0
      for node in nodes{
        if is-top(node){
          seen+=1
          pagebreak(weak:true)
          v(top-space)
          if chapter-fig{reset-objects()}
          if bare-intro and seen==1{
            show heading.where(level:1):set heading(numbering:none)
            node
            counter(heading).update(0)
          }else{node}
        }else{
          if cumulative and seen > 1 and seen < chapters.len(){
            show heading:set heading(outlined:false)
            node
          }else{node}
        }
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      if app-count>1{major([APPENDICES],[])}
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:41.4pt,sticky:true,align(center,[
        #if app-count>1{[Appendix #context counter(heading).display("A"): ]}else{[APPENDIX: ]}
        #it.body
      ]))
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:6pt,align(left,[Table #if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}#counter(figure.where(kind:table)).display("1") cont.]))
      })
      set figure(numbering:n=>[#if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}#n])
      if not app-nodes.any(is-top){v(top-space);reset-objects();heading(level:1,[Supplementary Material])}
      let first=true
      for node in app-nodes{
        if is-top(node){
          if not first or app-count<=1{pagebreak(weak:true);v(top-space)}
          first=false
          reset-objects()
        }
        node
      }
    }
    if not meta.is_blind and has(at("vita")){major([BIOGRAPHICAL SKETCH],at("vita"))}
  }
}
