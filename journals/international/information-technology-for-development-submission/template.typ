#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let is-final=mode=="final"
  let leading=if is-final{1.8pt}else{15.6pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:if is-final{"us-letter"}else{g("paper_size",d:"us-letter")},margin:if is-final{1.5in}else{1in},numbering:if is-final{none}else{"1"},number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if is-final{2em}else{.5in},all:false),leading:leading,spacing:if is-final{0pt}else{15.6pt},justify:is-final)
  set heading(numbering:none)
  show heading:set text(font:if is-final{latin-sans}else{latin-serif},size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:leading,spacing:15.6pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:if is-final{1.5pt}else{9pt},spacing:if is-final{0pt}else{9pt},justify:is-final)
  set footnote.entry(separator:line(length:30%))
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",t)))}
  let identity(bio:true)={
    if not named{return}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#text(size:12pt,a.name)#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join(linebreak())))
      for (i,u) in all.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{if has(a.at("email",default:"")){block(width:100%,align(center,[Correspondence: #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.name — #a.orcid]))};if has(a.at("address",default:"")){block(width:100%,align(center,[#a.name: #a.address]))};if has(a.at("phone",default:"")){block(width:100%,align(center,[#a.name — Telephone: #a.phone]))}}
    }
    if bio{sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[Biographical notes];s("author-bios");parbreak()}
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let front()={
    if has(g("title")){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",g("title"))))};identity()
  }
  let declarations()={
    let k(base)=if named{base}else{base+"-blind"}
    sect("CRediT roles",k("author-contributions"))
    sect("Disclosure statement",k("conflicts"))
    if named{sect("Funding","funding")}
    sect("Data availability statement",k("data-availability"))
    sect("Ethics",k("ethics"))


    sect("Preregistration",k("preregistration"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    if not is-final{pagebreak(weak:true)}else{parbreak()}
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:if is-final{8pt}else{15.6pt},hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      if not is-final{pagebreak(weak:true)}else{parbreak()}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let endnotes(manual:true)=if manual and (available("endnotes") or available("notes")){
    heading(numbering:none)[Notes];s("endnotes");s("notes")
  }
  let article-label=("research":"Research Article","practitioner":"Practitioner Paper","opinion":"Research Opinion","review":"Book Review").at(g("article_type",d:"research"),default:"Research Article")
  let abstract-block()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
  let ai-method-key=if named{"ai-methods"}else{"ai-methods-blind"}
  let disclosure-ai()=if available(ai-key) or available(ai-method-key){
    heading(numbering:none)[Declaration of AI]
    s(ai-key);if available(ai-key) and available(ai-method-key){parbreak()};s(ai-method-key);parbreak()
  }
  let main-body()={
    s("body");s("tables");s("figures")
    if named{sect("Acknowledgments","acknowledgements")}
    disclosure-ai()
    declarations();endnotes()
    if is-final{appendix();sect("Supplementary material","supplement");refs()}
    else{refs();appendix();sect("Supplementary material","supplement")}
  }
  if mode=="title"{
    title-block();identity();block([#article-label]);word-count();abstract-block();contributors()
  }else if mode=="cover"{
    title-block(t:[Cover letter]);title-block();identity();block([#article-label]);s(if named{"cover-letter"}else{"cover-letter-blind"});disclosure-ai()
  }else{
    if not is-final{title-block();identity();block([#article-label]);word-count();abstract-block();contributors()}
    main-body()
    if mode=="complete"{sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
  }
}
