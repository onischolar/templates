#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let titlepage=meta.at("export_part",default:"manuscript")=="title-page"
  let displayfont=("Aptos Display",)+latin-sans
  let authorfont=("Aptos",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:context if counter(page).get().first()>1{align(right,counter(page).display())})
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:7.95pt,spacing:7.95pt,first-line-indent:(amount:7mm,all:true))
  set heading(numbering:(..ns)=>if ns.pos().len()<=2{numbering("1.1.",..ns.pos())})
  show heading:set text(font:displayfont,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:18pt,below:4pt)
  show heading.where(level:2):set block(above:8pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  set list(marker:[–],indent:7mm)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:1.5pt)
  set table(align:left+top,stroke:.5pt)
  set figure.caption(separator:[. ])
  show: oni-figures.with(layout:p=>{
    let cap=block(width:100%,sticky:p.kind==table,above:8pt,below:6pt,{
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt)
      align(left,[#if p.number!=none{[#p.number. ]}#p.title])
      if p.translated!=none{parbreak();align(left,p.translated)}
    })
    if p.kind==table{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:4pt,below:12pt,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  let fields=(("abstract-objective",[Objective:]),("abstract-methods",[Research Design & Methods:]),("abstract-findings",[Findings:]),("abstract-implications",[Implications/Recommendations:]),("abstract-contribution",[Contribution:]))
  let structured=fields.any(e=>has(s(e.first())))
  block(width:100%,below:18pt,{
    set par(justify:false,first-line-indent:0pt,leading:2pt)
    text(font:displayfont,size:16pt,weight:"bold",[Krakow Review of Economics and Management])
    parbreak()
    text(font:displayfont,size:14pt,[Zeszyty Naukowe Uniwersytetu Ekonomicznego w Krakowie])
    parbreak()
    v(3pt)
    line(length:100%,stroke:.5pt)
    text(font:authorfont,size:12pt,[ISSN 1898-6447 · e-ISSN 2545-3238])
  })
  block(width:100%,below:24pt,{
    set par(justify:false,first-line-indent:0pt,leading:2.7pt)
    text(font:displayfont,size:18pt,hyphenate:false,meta.title)
  })
  let authorblock()=if au.len()>0{
    heading(numbering:none,[Authors])
    for a in au{
      block(width:100%,above:6pt,below:4pt,{
        set par(justify:false,first-line-indent:0pt,leading:1.65pt)
        text(font:authorfont,size:11pt,a.name)
        let aff=a.at("affiliation",default:"")
        let mail=a.at("email",default:"")
        let orcid=a.at("orcid",default:"")
        if has(aff) or has(mail) or has(orcid){
          parbreak()
          text(font:authorfont,size:9pt,[
            #if has(aff){[Affiliation: #aff]}
            #if has(mail){[ e-mail: #mail]}
            #if has(orcid){[ ORCID: #orcid]}
          ])
        }
      })
    }
  }
  authorblock()
  let declarations(empty:false)=if named{
    if empty or has(s("author-contributions")){
      heading(numbering:none,[Authors’ Contribution])
      s("author-contributions")
    }
    if empty or has(s("funding")) or has(s("acknowledgements")){
      heading(numbering:none,[Acknowledgement and Financial Disclosure])
      s("acknowledgements")
      s("funding")
    }
    if empty or has(s("conflict-of-interest")){
      heading(numbering:none,[Conflict of Interest])
      s("conflict-of-interest")
    }
  }
  if titlepage{
    declarations(empty:true)
  }else{
    if has(s("abstract")) or structured{
      line(length:100%,stroke:.5pt)
      heading(numbering:none,[Abstract])
      {
        set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
        if has(s("abstract")){s("abstract");parbreak()}
        if structured{
          for (k,t) in fields{[#strong(t) #s(k)];parbreak()}
        }
      }
    }
    if meta.keywords_list.len()>0{set par(first-line-indent:0pt);[Keywords: #meta.keywords_list.join(", ")];parbreak()}
    if has(meta.at("jel_codes",default:"")){set par(first-line-indent:0pt);[JEL Classification: #meta.jel_codes];parbreak()}
    if has(s("abstract")) or structured or meta.keywords_list.len()>0 or has(meta.at("jel_codes",default:"")){block(above:4pt,below:6pt,line(length:100%,stroke:.5pt))}
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      let n(i)=[#numbering("A",counter(heading).get().first())#i]
      show figure.where(kind:image):set figure(numbering:n)
      show figure.where(kind:table):set figure(numbering:n)
      set math.equation(numbering:i=>[(#n(i))])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
    declarations()
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:7mm)
    }
  }
}
