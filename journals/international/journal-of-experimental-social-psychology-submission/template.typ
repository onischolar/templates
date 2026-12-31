#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.caption: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:5pt,stroke:(x:none,y:.5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block

  let flow(x)={if has(x){oni-run-in-headings(x)}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-aff=authors.map(affs).flatten().dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
    if authors.len()>0{
      let aff-index(a)=affs(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(",")
      let current=authors.filter(a=>has(a.at("present_address",default:"")))
      align(center,authors.map(a=>[#a.name#if aff-index(a)!=""{super(aff-index(a))}#if has(a.at("present_address",default:"")){super(str(current.position(v=>v==a)+1))}]).join(", "))
      for (i,u) in all-aff.enumerate(){block(width:100%,align(center,[#super(numbering("a",i+1)) #u]))}
      for (i,a) in current.enumerate(){block([#super(str(i+1)) Present address (#a.name): #a.present_address])}
      let cor=authors.filter(a=>a.at("corresponding",default:false))
      if cor.len()==0{cor=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in cor{
        block([Correspondence: #a.name])
        for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(v){block(v)}}
      }
      for a in authors{
        if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
      }
    }
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let title-private()={
    if named{
      ident()
      sec("Acknowledgments","acknowledgements")
      sec("Declaration of competing interests","conflicts")
    }
  }
  let main-private()={
    if named{
      sec("Funding","funding")
      sec("CRediT authorship contribution statement","author-contributions")
    }
    if named{sec("Ethics approval","ethics")}else{sec("Ethics approval","ethics-blind")}
    if named{sec("Data availability","data-availability")}else{sec("Data availability","data-availability-blind")}
    sec("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let abstract()={
    sec("Abstract","abstract")
    if meta.keywords_list.len()>0{
      block(width:100%,[
        #emph[Keywords:] #meta.keywords_list.join("; ")
      ])
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else{s("bib_manual")}
    }
  }
  let appendices()={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter.#n])
          set math.equation(numbering:n=>[(#letter.#n)])
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter.]}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let figures-export()={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==image{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      figure(x.body,kind:image,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    sec("Figure captions","figure-captions")
  }
  if mode=="title"{
    titleline()
    let types=(research:"Research article",case:"Case Report",registered1:"Registered Report Stage I",registered2:"Registered Report Stage II")
    block(types.at(g("article_type",d:"research"),default:"Research article"))
    title-private()
  }else if mode=="supplement"{
    titleline(t:[Supplementary material])
    titleline()
    flow(s("supplement"))
    if has(s("supplement")){refs()}
  }else if mode=="figures"{
    titleline(t:[Figures])
    figures-export()
  }else if mode=="cover"{
    titleline(t:[Cover letter])
    titleline()
    if named{ident();flow(s("cover-letter"))}
  }else{
    titleline()
    if named{
      if mode=="review-copy"{title-private();pagebreak(weak:true);titleline()}
      else{ident()}
    }
    abstract()
    flow(s("body"))
    sec("Research disclosure","research-disclosure")
    sec("Open Practices","open-practices")
    main-private()
    sec("Additional figures","figures")
    sec("Additional tables","tables")
    sec("Figure captions","figure-captions")
    refs()
    appendices()
    if mode=="review-copy"{
      sec("Supplementary material","supplement")
      if named{sec("Cover letter","cover-letter")}
    }
  }
}
