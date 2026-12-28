#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Fig.")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:6.35mm,all:true),leading:8.7pt,spacing:8.7pt)
  let chap-num(..nums)=[#numbering("1.1",..nums.pos()).]
  set heading(numbering:chap-num)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(center)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1,numbering:chap-num):h=>{counter(math.equation).update(0);h}
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:8.7pt)
  show heading.where(level:2):set text(size:14pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"normal",weight:"bold")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:11pt)
  show figure.caption:set figure.caption(separator:[. ])
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:center+horizon,stroke:.5pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let eq-num(n)=[(#calc.max(1,counter(heading).get().first()).#n)]
  set math.equation(numbering:eq-num,number-align:left,supplement:[Eq.])
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else if e!=none and e.func()==math.equation and e.numbering==eq-num{
      let chapter=calc.max(1,counter(heading).at(e.location()).first())
      link(it.target,[Eq. (#chapter.#counter(math.equation).at(e.location()).first())])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    {
      show heading: set text(size: 12pt)
      heading(level:1,numbering:none,n)
    }
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    let languages=(pl:[Polish],ru:[Russian],uk:[Ukrainian],bg:[Bulgarian],cs:[Czech],sk:[Slovak],de:[German],fr:[French],es:[Spanish],pt:[Portuguese],it:[Italian],ro:[Romanian],hu:[Hungarian],zh:[Chinese],ja:[Japanese],ko:[Korean],hr:[Croatian],sr:[Serbian],el:[Greek],tr:[Turkish],ar:[Arabic])
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.index)
    set text(size:10pt)
    oni-bib-default(mode:"grid",entries:entries.map(e=>{
      let lang=languages.at(e.lang,default:none)
      if lang==none{e}else{e+(body:[#e.body (in #lang)])}
    }),leading:1.5pt,entry-spacing:1.5pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let private-note(i,a)={
    let degree=g("academic_titles").split(regex(";[ ]*")).at(i,default:"")
    let addr=g("postal_address").split(regex(";[ ]*")).at(i,default:"")
    let af=a.at("affiliation",default:"")
    let em=a.at("email",default:"")
    let orcid=a.at("orcid",default:"")
    if has(degree){degree;[, ]}
    if has(af){af}
    if has(addr){[, #addr]}
    if has(em){[, e-mail: #link("mailto:"+em,em)]}
    if has(orcid){[, ORCID: #link("https://orcid.org/"+orcid,orcid)]}
  }
  {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(right,block(inset:(right:5mm),strong(g("paper_type"))))
    v(15mm)
    align(center,text(size:18pt,weight:"bold",meta.title))
    if not meta.is_blind and au.len()>0{
      v(12mm)
      align(center,text(size:14pt,weight:"bold",{
        for (i,a) in au.enumerate(){
          let note=private-note(i,a)
          [#a.name#if has(note){footnote(note)}]
          if i < au.len()-1{[, ]}
        }
      }))
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(12mm)
      block(inset:(x:5mm),{
        set text(size:10pt)
        set par(first-line-indent:0pt,justify:true,leading:1.5pt,spacing:1.5pt)
        if has(s("abstract")){[*Abstract:* #s("abstract")]}
        if meta.keywords_list.len()>0{parbreak();v(7pt);[*Keywords:* #meta.keywords_list.sorted().join(", ")]}
      })
    }
  }
  if ("introduction","body","conclusion","appendix","bibliography","figures","tables","abstract-pl").any(k=>has(s(k))){
    pagebreak(weak:true)
    if has(s("introduction")){heading(level:1,[Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading(level:1,[Conclusions]);s("conclusion")}
    if not meta.is_blind{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Data availability],s("data-availability"))
      field([Author note],s("author-note"))
    }
    field([Conflict of interest],s("competing-interests"))
    field([Ethics],s("ethics-statement"))
    s("figures");s("tables");s("figure-legends")
    bib-section([References])
    appendix()
    if has(s("abstract-pl")) or has(g("title_pl")) or has(g("keywords_pl")){
      pagebreak(weak:true)
      align(center,text(size:11pt,weight:"bold",if has(g("title_pl")){g("title_pl")}else{[Streszczenie]}))
      if has(g("keywords_pl")){align(center,text(size:9pt,[*Słowa kluczowe:* #g("keywords_pl")]))}
      if has(s("abstract-pl")){
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        [*Streszczenie:* #s("abstract-pl")]
      }
    }
  }
}
