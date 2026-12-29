#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"",())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:15mm,right:13.5mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:9.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.5pt,spacing:2.5pt,first-line-indent:(amount:4mm,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:9.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:9pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  set table(inset:3pt,align:left+top,stroke:none)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:e=>context if not query(<gsc-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("gsc-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<gsc-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<gsc-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:2pt,text(size:9pt)[#super(e.mark) #e.body])
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let addresses=authors.filter(a=>has(a.at("present_address",default:"")))
  let ident(front:false,address-notes:true)=if named{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
    if authors.len()>0{
      block(width:100%,text(size:11pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if address-notes and has(a.at("present_address",default:"")){if front{super(str(addresses.position(v=>v==a)+1))}else{footnote([Present address: #a.present_address])}}]).join([, ])))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:8pt,style:"italic")[#super(numbering("a",i+1)) #u])}
      for a in authors.filter(a=>has(a.at("email",default:""))){
        block(text(size:8pt)[#if a.at("corresponding",default:false){[Correspondence: ]} #a.name: #a.email])
      }
    }
    if has(g("correspondence_phone")){block(text(size:8pt)[Tel.: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block(text(size:8pt)[Fax: #g("correspondence_fax")])}
    if has(s("contact-details")){block(text(size:8pt,s("contact-details")))}
  }
  let head()={
    set par(first-line-indent:0pt,justify:false)
    if has(title){block(width:100%,below:8pt,sticky:true,text(size:16pt,weight:"bold",title))}
    ident(front:true)
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(6pt)
      line(length:100%,stroke:.6pt)
      grid(columns:(60mm,1fr),column-gutter:6mm,
        {text(size:9pt,weight:"bold",tracking:.7pt)[ARTICLE INFO];line(length:100%,stroke:.4pt);if meta.keywords_list.len()>0{block(text(size:8.5pt,style:"italic")[Keywords:]);for kw in meta.keywords_list{block(text(size:8.5pt,kw))}}},
        {text(size:9pt,weight:"bold",tracking:.7pt)[ABSTRACT];line(length:100%,stroke:.4pt);set text(size:8.5pt);s("abstract")})
      line(length:100%,stroke:.6pt)
    }
    v(6pt)
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let ps=a.at("children",default:(a,))
    let cuts=range(ps.len()).filter(i=>ps.at(i).func()==heading and ps.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let l=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:ps.len())}else{ps.len()}
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>l+"."+str(n))
        set math.equation(numbering:n=>[(#(l+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{l}else{l+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:9pt,below:5pt,sticky:true,strong([Appendix #l#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        ps.slice(start,end).join()
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
  let statements()={
    if named{
      section([Acknowledgments],"acknowledgements")
      section([Funding],"funding")
      section([CRediT authorship contribution statement],"author-contributions")
      section([Declaration of competing interests],"competing-interests")
      section([Data availability],"data-availability")
      section([Declaration of generative AI and AI-assisted technologies in the writing process],"ai-declaration")
    }else{
      section([Declaration of competing interests],"competing-interests-blind")
      section([Data availability],"data-availability-blind")
      section([Declaration of generative AI and AI-assisted technologies in the writing process],"ai-declaration-blind")
    }
  }
  let article-body()={s("body");section([Experimental],"experimental");s("figures");s("tables");appendix()}
  let graphical()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:8pt,text(size:12pt,weight:"bold")[Graphical abstract])
    if has(title){block(width:100%,below:8pt,text(size:15pt,weight:"bold",title))}
    ident(address-notes:mode!="complete")
    if has(s("graphical-abstract")){
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
    s("graphical-text")
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    if has(title){block(text(size:15pt,title))}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if mode=="supplement"{refs()}
  }
  let artwork(content,legends:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,caption:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gsc-art>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):f=>none
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<gsc-source-note>])}
    pdf.artifact(content)
  }
  let rendered-art(legends:false)=context{
    for (i,x) in query(<gsc-art>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.caption!=none or x.n!=none{block(width:100%,above:5pt,[*Fig. #x.n.* #x.caption])}
      if x.translated!=none{x.translated}
      if x.note!=none{x.note}
      if x.footnotes!=none and not legends{x.footnotes}
    }
    section([Additional figure captions],"figure-legends")
  }
  if mode=="graphical-abstract"{graphical()}
  else if mode=="supplement"{supplement()}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<gsc-source-note>).any(m=>m.value==f.note.location()){f}
    heading(numbering:none,if mode=="figures"{[Figures]}else{[Figure captions]})
    artwork(article-body())
    rendered-art(legends:mode=="captions")
  }else{
    let front=head()
    set page(columns:2)
    set columns(gutter:6.35mm)
    context if oni-exceeds-page(front,columns:1,share:.6){page(columns:1,front)}
    else{place(top,scope:"parent",float:true,clearance:6pt,front)}
    if addresses.len()>0 or has(s("abbreviations")){
      block(width:100%,text(size:8pt)[
        #if addresses.len()>0{[Author notes: ];for a in addresses{footnote([Present address (#a.name): #a.present_address])}}
        #if has(s("abbreviations")){[Abbreviations ];footnote(s("abbreviations"))}
      ])
    }
    if has(s("nomenclature")){section([Nomenclature],"nomenclature")}
    article-body()
    statements()
    refs()
    section([Additional figure captions],"figure-legends")
    if mode=="complete"{
      set page(columns:1)
      if has(s("graphical-abstract")) or has(s("graphical-text")){pagebreak(weak:true);graphical()}
      if has(s("supplement")){pagebreak(weak:true);supplement()}
    }else{
      if has(s("graphical-abstract")) or has(s("graphical-text")){block([Graphical abstract is supplied as a separate file.])}
      if has(s("supplement")){block([Supplementary material is supplied separately.])}
    }
  }
}
