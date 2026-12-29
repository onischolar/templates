#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),("ai-declaration","ai-declaration-blind")) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{[(continued)]},repeat-caption:true)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let small-size=9pt
  let address-people=authors.filter(a=>has(a.at("present_address",default:"")))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:2pt,entry-spacing:0pt)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:111pt,bottom:97pt,left:55pt,right:54pt),columns:2,header:context{
    let p=counter(page).get().first()
    if p>1{
      set text(size:8pt)
      if calc.even(p){[#p #h(10pt)#if named{emph(g("running_authors"))}]}
      else{align(right,[#emph(g("running_title")) #h(10pt)#p])}
    }
  },footer:context{if counter(page).get().first()==1{align(center,[1])}})
  set columns(gutter:32.5pt)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
  show heading.where(level:3):set block(below:3pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ #h(.5em)])
  show figure.caption:set text(size:small-size)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:small-size)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  set footnote(numbering:"a")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,header:none,footer:none,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="supplement"{
    set page(columns:1,header:none,footer:none,numbering:"1")
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  let front-abstract()={
    if has(s("abstract")){
      let a={
        show footnote:f=>[(#f.body)]
        if mode=="main"{
          show math.equation: e=>if e.block{text[(Displayed equation not permitted in abstract; retained in complete proof.)]}else{e}
          show link: e=>if repr(e.dest).starts-with("<oni-ref-"){text[(Reference not permitted in abstract; retained in complete proof.)]}else{e}
          show super: e=>if repr(e.body).contains(regex("[0-9]")){text[(Superscript reference-like text retained in complete proof.)]}else{e}
          s("abstract")
        }else{s("abstract")}
      }
      block(width:100%,inset:(x:36pt),above:8pt,below:8pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        a
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,inset:(x:36pt),text(size:9pt,[#emph[Keywords:] #meta.keywords_list.join("; ")]))
    }
  }
  if has(meta.title) or authors.len()>0 or has(s("abstract")){
    place(top,scope:"parent",float:true,clearance:17pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if has(meta.title){block(width:100%,below:14pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
      if named{
        for a in authors{
          block(width:100%,above:6pt,below:6pt,align(center,[
            #text(size:10pt,a.name)
            #if has(a.at("present_address",default:"")){super(numbering("*",address-people.position(x=>x==a)+1))}
            #for u in units(a){linebreak();emph(u)}
            #for field in ("address","email","orcid","note"){
              let val=a.at(field,default:"")
              if has(val){linebreak();emph(val)}
            }
          ]))
        }
        if has(s("author-note")){block(width:100%,align(center,s("author-note")))}
        if has(s("contact-details")){block(width:100%,align(center,s("contact-details")))}
      }
      front-abstract()
    }))
  }
  if named{
    for (i,a) in address-people.enumerate(){
      show footnote: _=>[]
      footnote(numbering:n=>numbering("*",i+1),[#a.name: #a.present_address])
    }
  }
  counter(footnote).update(0)
  section("nomenclature",[Nomenclature])
  slots.at("body",default:[])
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:8pt,below:3pt,sticky:true,[
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){[. ];h.body}
        ])
      }
      if majors.len()==0{block(width:100%,above:8pt,below:3pt,sticky:true,[Appendix])}
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{
          groups.push(current)
          current=()
        }
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let number=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{number+=1}
        let letter=numbering("A",calc.max(1,number))
        counter(math.equation).update(0)
        {
          set math.equation(numbering:i=>[(#letter.#i)])
          group.join()
        }
      }
    }
  }
  section("data-availability",[Data Availability])
  if named{
    section("author-contributions",[Author Contributions])
    if has(s("acknowledgements")) or has(s("funding")){
      heading(numbering:none)[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
    section("competing-interests",[Competing Interests])
  }
  section("ai-declaration",[AI Use Disclosure])
  if has(s("supplementary")){notice([Supporting material is supplied separately.])}
  refs()
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }else{
    
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}
