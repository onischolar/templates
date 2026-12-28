#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:8pt,below:4pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:10pt)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(justify:false,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote: it => {h(.25em); [(#it.body)]; text(style:"italic")[ — ICOPS does not accept footnotes in the abstract; integrate this note into the text.]}
  show footnote.entry: _=>none
  set footnote.entry(separator:none)
  show math.equation: it => [
    #text(style:"italic")[ICOPS does not accept mathematical expressions in the abstract. Rewrite this expression as text: ]#it
  ]
  if has(meta.title){
    block(width:100%,below:6pt,align(center,text(size:16pt,meta.title)))
  }
  if people.len()>0{
    block(width:100%,below:6pt,{
      set par(justify:false,leading:2pt)
      text(size:10pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if has(a.at("email",default:"")){[, #a.email]}else if has(a.at("orcid",default:"")){[, #a.orcid]}]).join([; ]))
    })
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:2pt,text(size:10pt,weight:"bold",[#super(str(i+1)) #u]))
    }
    v(4pt)
  }
  if has(s("abstract")){s("abstract")}
  if meta.keywords_list.len()>0{
    block(width:100%,text(size:10pt,[#emph[Keywords:] #meta.keywords_list.join("; ")]))
  }
  s("body")
  if not meta.is_blind{
    let fund=meta.at("funding",default:"")
    if has(fund){block(width:100%,text(size:10pt,fund))}
    if has(s("acknowledgements")){block(width:100%,text(size:10pt,s("acknowledgements")))}
  }
  if has(s("appendix")){
    block(width:100%,text(size:10pt,style:"italic",[ICOPS proceedings abstracts must fit on one page. Additional material follows here for review; condense the submission before uploading.]))
    let ap=s("appendix")
    let pieces=ap.fields().at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}
    else{render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}
  }
  context if counter(page).get().first()>1 and not has(s("appendix")){
    block(width:100%,text(size:10pt,style:"italic",[ICOPS requires a one-page proceedings abstract. Shorten the text or prepare a separate full manuscript before uploading.]))
  }

}
