#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],(),"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affiliations(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(affiliations).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let section(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if authors.len()>0{block(authors.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(x=>numbering("a",aff.position(y=>y==x)+1)).join(","))}#if a.at("corresponding",default:false){super[\*]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]))}
    for (i,u) in aff.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{
      if has(a.at("email",default:"")){block([#a.name: #a.email])}
      if has(a.at("address",default:"")){block(a.address)}
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let interests()={
    heading(numbering:none)[Declarations of interest]
    if has(s("conflicts")){s("conflicts")}
    else if g("conflict_status")=="none"{[Declarations of interest: none.]}
  }
  let private()={section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions");interests()}
  let ai()={
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if has(s(key)){section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",key)}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)}
  let appendix()={
    let body=s("appendix")
    if not has(body){return}
    let pieces=body.at("children",default:(body,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let begin=if i==0{0}else{cuts.at(i)}
      let finish=if cuts.len()==0{pieces.len()}else{cuts.at(i+1,default:pieces.len())}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(begin,finish).join()
      }
    }
  }
  if mode=="title"{title();if named{ident();private()}else{if has(s("conflicts-blind")){section("Declarations of interest","conflicts-blind")}}}
  else if mode=="highlights"{heading(numbering:none)[Highlights];s("highlights")}
  else if mode=="graphical-abstract"{heading(numbering:none)[Graphical abstract];s("graphical-abstract")}
  else if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");references()}
  else {
    title()
    if named{ident()}
    abstract()
    s("body")
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    appendix()
    if named{private()}else{section("Declarations of interest","conflicts-blind")}
    section("Ethical approval",if named{"ethics"}else{"ethics-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    ai()
    references()
    if mode=="complete"{
      section("Highlights","highlights")
      section("Graphical abstract","graphical-abstract")
      section("Supplementary material","supplement")
    }
  }
}
