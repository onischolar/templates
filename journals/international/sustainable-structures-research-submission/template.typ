#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let title=meta.title
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context {
    if counter(page).get().first()>1 and mode in ("manuscript","complete"){
      align(left,text(size:9pt,if named and has(g("short_title")){[#g("short_title") — SUST]}else{[SUST]}))
    }
  },footer:context{align(center,text(size:9pt,counter(page).display("1")))})
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:4.65pt,justify:true,first-line-indent:(amount:22pt,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:4.65pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  set figure(gap:7.8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. #h(.15em)])
  show figure.caption:it=>block(width:100%,sticky:it.position==top,{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    align(center,[#strong[#it.supplement #context it.counter.display(it.numbering).] #it.body])
  })
  show figure:set block(above:7.8pt,below:7.8pt)
  set table(stroke:(_,y)=>(top:if y==0{1.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:4pt,align:left+horizon)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show:oni-figures
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  let identity()={
    if named and people.len()>0{
      let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
      let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has)
      let units=people.map(aff).flatten().dedup()
      let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
      block(width:100%,above:8pt,below:12pt,align(center,plain(people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join(", "))))
      for (i,u) in units.enumerate(){block(width:100%,text(size:9pt,align(center,plain([#super(numbering("a",i+1))#u]))))}
      for a in people{
        if a.at("corresponding",default:false) or has(a.at("present_address",default:"")){
          block(width:100%,align(center,text(size:9pt,plain([#if a.at("corresponding",default:false){[*Corresponding Author:* #a.name#if has(a.at("email",default:"")){[. Email: #a.email]}#if has(a.at("address",default:"")){[. #a.address]}]}#if has(a.at("present_address",default:"")){[. Present address: #a.present_address]}]))))
        }
      }
      if has(s("contact-details")){block(width:100%,align(center,text(size:9pt,plain(s("contact-details")))))}
    }
  }
  let front()={
    plain(text(size:10pt,[Sustainable Structures#linebreak()ISSN: 2789-3111 (Print); ISSN: 2789-312X (Online)#linebreak()#link("https://www.sustain-dpl.com/journal/sust")]))
    if has(g("doi")){plain(text(size:10pt,[DOI: #g("doi")]))}
    if has(g("article_type")){block(width:100%,above:15pt,text(size:10pt,weight:"bold",style:"italic",upper(g("article_type"))))}
    if has(title){block(width:100%,above:31.2pt,below:12pt,sticky:true,align(center,plain(text(size:14pt,weight:"bold",title))))}
    identity()
    if has(s("abstract")) or meta.keywords_list.len()>0{
      block(width:100%,above:31.2pt,inset:(left:70.85pt,right:70.85pt),{
        set text(size:10pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        if has(s("abstract")){[*Abstract:* #s("abstract")];parbreak();v(15.6pt,weak:true)}
        if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")]}
      })
    }
  }
  let declaration(t,k,status,empty)={
    if has(s(k)) or g(status,d:"unspecified")=="none"{
      heading(numbering:none,t)
      if has(s(k)){s(k)}else{empty}
      parbreak()
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:20pt)}else{s("bib_manual")}
  }
  let appendix()={
    let x=s("appendix")
    if has(x){
      let ns=if x.has("children"){x.children}else{(x,)}
      let cs=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cs.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cs.at(i)}
        let stop=cs.at(i+1,default:ns.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:4.65pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cs.len()==0{heading(level:1)[Appendix]}
          ns.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={sec("Supplementary material","supplement");if has(s("supplement")){refs()}}
  if mode=="cover"{
    if named{
      if has(title){block(width:100%,align(center,strong(title)))}
      identity()
      sec("Cover letter","cover-letter")
    }
  }else if mode=="highlights"{sec("Highlights","highlights")}
  else if mode=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,header:none,footer:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }else if mode=="supplement"{supplement()}
  else{
    front()
    s("body")
    s("tables")
    s("figures")
    if has(s("figure-legends")){sec("Additional figure captions","figure-legends")}
    if named{
      sec("Acknowledgement","acknowledgements")
      declaration([Funding Statement],"funding","funding_status",[The author(s) received no specific funding for this study.])
      sec("CRediT authorship contribution statement","author-contributions")
      declaration([Conflicts of Interest],"conflicts","conflict_status",[The authors declare that they have no conflicts of interest to report regarding the present study.])
      sec("Ethics","ethics")
      sec("Data Availability Statement","data-availability")
      sec("AI use disclosure","ai-declaration")
    }else{
      sec("Ethics","ethics-blind")
      sec("Conflicts of Interest","conflicts-blind")
      sec("Data Availability Statement","data-availability-blind")
      sec("AI use disclosure","ai-declaration-blind")
    }
    refs()
    appendix()
    if mode=="complete"{
      if has(s("highlights")){pagebreak(weak:true);sec("Highlights","highlights")}
      if has(s("graphical-abstract")){pagebreak(weak:true);sec("Graphical abstract","graphical-abstract")}
      if has(s("supplement")){pagebreak(weak:true);sec("Supplementary material","supplement")}
      if named and has(s("cover-letter")){pagebreak(weak:true);sec("Cover letter","cover-letter")}
    }else{
      if has(s("highlights")){plain(emph[Highlights are supplied as a separate file.])}
      if has(s("graphical-abstract")){plain(emph[Graphical abstract is supplied as a separate file.])}
      if has(s("supplement")){plain(emph[Supporting material is supplied as a separate file.])}
      if named and has(s("cover-letter")){plain(emph[The cover letter is supplied separately.])}
    }
  }
}
