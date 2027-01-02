#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part",d:"main")
  let kind=get("article_type",d:"Research Article")
  let field(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:(amount:18pt,all:false))
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","complete")
  show figure.where(kind:table):set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,text(size:14pt,weight:"bold",h.body))
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
  show table:set text(size:12pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let contacts=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("note",default:"")){footnote(numbering:_=>"")[#a.note]}#if has(a.at("present_address",default:"")){footnote(numbering:_=>"")[Present address: #a.present_address]}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
      for a in people{
        let details=("department","location","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a in contacts{details.push("Corresponding author")}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
    }

  }
  let title(with-identity:true)={
    if has(get("collection")){block(get("collection"))}
    if has(kind){block(kind)}
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
    if has(get("short_title")){block([Short title: #get("short_title")])}
    if with-identity{identity()}
  }
  let abstract()={
    let labels=(("Question(s):","abstract-questions"),("Study area:","abstract-study-area"),("Methods:","abstract-methods"),("Results:","abstract-results"),("Conclusions:","abstract-conclusions"))
    if present("abstract") or labels.any(x=>present(x.at(1))){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (label,key) in labels{if present(key){[#strong(label) #s(key) ]}}
      parbreak()
    }
    section("Taxonomy","taxonomy")
    section("Syntaxonomy","syntaxonomy")
    section("Abbreviations","abbreviations")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.filter(has).sorted().join(", ")])}
  }
  let declarations()={
    heading(numbering:none)[Additional information]
    section("Conflict of interest",field("conflicts"),required:true)
    section("Ethics statement",field("ethics"),required:true)
    section("Use of AI",field("ai-declaration"),required:true)
    section("Funding",field("funding"),required:true)
    section("Data availability",field("data-availability"),required:true)
    section("Author contributions",field("author-contributions"),required:people.len()>1 or not named)
    if named{section("Acknowledgements","acknowledgements")}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:e=>context{
    if not query(<jog-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jog-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(b)=context{
    let owner=here()
    counter("jog-table-note").update(0)
    {
      show footnote:f=>{
        counter("jog-table-note").step()
        context {
          let mark=numbering("a",counter("jog-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jog-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<jog-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let ordinary-notes(body)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jog-source-note>]);[ (#f.body)]}
    body
  }
  show:oni-figures.with(layout:p=>{
    let caption={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number). #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    let contents={
      if p.above{caption;v(5pt,weak:true)}
      p.body
      if not p.above{v(5pt,weak:true);caption}
      if p.note!=none{block(p.note)}
    }
    if p.kind==table{table-body(contents)}else{contents;p.footnotes}
  })
  let appendix()=if present("appendix"){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=str(i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter – #h.body]))
        set math.equation(numbering:n=>[(#letter.#n)])
        if cuts.len()==0{heading(level:1)[Appendix]}
        ordinary-notes(oni-run-in-headings(nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join(),levels:(4,5,6)))
      }
    }
  }
  let content()=ordinary-notes({oni-run-in-headings(s("body"),levels:(4,5,6));s("figures");s("tables")})
  let collect(body,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jog-art>])
      if not source-only and n!=none{block([#if f.kind==image{[Figure]}else{[Table]} #n near here])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jog-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<jog-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jog-source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let art(kind,legends:false)=context{
    let rows=query(<jog-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and (rows.len()>0 or present("figure-legends")){if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure captions]}
    for (i,x) in rows.enumerate(){
      if not legends and (i>0 or mode=="final"){pagebreak(weak:true)}
      let caption()=if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]}#if x.n!=none{[ #x.n]}] #if x.title!=none{x.title}])}
      let notes()={
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
      if legends{caption();notes()}
      else if kind==table{caption();table-body(x.body);notes()}
      else{
        if x.n!=none{block([Figure #x.n])}
        align(center,x.body)
      }
    }

  }
  let supplement(include-description:true)={
    heading(numbering:none)[Supplementary material]
    if mode=="supplement"{block([Vegetation Classification and Survey]);if has(meta.title){block(meta.title)};identity()}
    set figure(numbering:n=>[S1.#n])
    set math.equation(numbering:n=>[(S1.#n)])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    if include-description{s("supplement-description")};s("supplement")
  }
  if mode=="title"{title();declarations();return}
  if mode=="supplement"{supplement();references();return}
  if mode in ("tables","figures"){collect({content();appendix()},source-only:true);art(if mode=="tables"{table}else{image});return}
  title(with-identity:named)
  abstract()
  counter(footnote).update(0)
  if mode=="final"{collect(content())}else{content()}
  declarations()
  references()
  if mode=="final"{
    collect(appendix())
    art(image,legends:true)
    art(table)
  }else{appendix()}
  if present("supplement-description") or present("supplement"){
    section("Supplementary material","supplement-description",required:true)
    if not present("supplement-description"){block([Supplementary material is provided in a separate file.])}
    if mode=="complete"{pagebreak(weak:true);supplement(include-description:false)}
  }
}
