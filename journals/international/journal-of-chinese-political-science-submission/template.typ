#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:5pt)
  show table.cell:set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,above:4pt,below:6pt,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for u in units{block(u)}
      for k in ("department","address","location","present_address","email","phone","orcid","note"){
        let v=a.at(k,default:"")
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Author note","author-note")
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    if named {
      section("Author contributions","author-contributions")
      section("Competing interests","conflicts")
      section("Data availability","data-availability")
      section("Ethics statement","ethics")
      section("AI use declaration","ai-declaration")
    }else{
      section("Competing interests","conflicts-blind")
      section("Data availability","data-availability-blind")
      section("Ethics statement","ethics-blind")
      section("AI use declaration","ai-declaration-blind")
    }
  }
  let nc=counter("jcps-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<jcps-note>).any(m=>m.value.origin==e.note.location()){e}}
  let endnote(it)=context{
    nc.step()
    context{let i=nc.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<jcps-note>#link(label("jcps-note-"+str(i)),super(str(i)))]}
  }
  let notes()=context{
    let entries=query(<jcps-note>).map(e=>e.value)
    if entries.len()>0 or present("notes") or (named and (present("acknowledgements") or present("funding"))){
      heading(numbering:none)[Notes]
      if named and (present("acknowledgements") or present("funding")){
        if present("acknowledgements"){block(s("acknowledgements"))}
        if present("funding"){block(s("funding"))}
      }
      for e in entries{block(width:100%,[#metadata(none)#label("jcps-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if present("notes"){s("notes")}
    }
  }
  let appendix()=if present("appendix"){
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    let starts=nodes.enumerate().filter(((i,c))=>c.func()==heading and c.fields().at("depth",default:1)==1).map(((i,c))=>i)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    let part(letter,b)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>letter+str(n))
      set math.equation(numbering:n=>"("+letter+str(n)+")")
      b
    }
    if starts.len()==0{heading(numbering:none)[Appendix A];counter(heading).update((1,));part("A",doc)}
    else{
      for (i,start) in starts.enumerate(){
        let stop=starts.at(i+1,default:nodes.len())
        nodes.at(start)
        part(numbering("A",i+1),((if i==0{nodes.slice(0,start)}else{()})+nodes.slice(start+1,stop)).join())
      }
    }
  }
  if mode=="title"{title();ident();if has(g("word_count")){block([Word count: #g("word_count")])};declarations();if named{section("Author biography","author-biography");section("Acknowledgments","acknowledgements");section("Funding","funding")}}
  else if mode=="cover"{title();ident();if named{s("cover-letter")}}
  else if mode=="supplement"{title();if named{ident()};section("Supplementary material","supplement");refs()}
  else{
    title()
    if named{ident()}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    abstract()
    {
      show footnote:endnote
      s("body")
      s("figures")
      s("tables")
      appendix()
    }
    declarations()
    if named{section("Author biography","author-biography")}
    notes()
    refs()
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}}
    else if present("supplement"){block(text(style:"italic",[Supplementary material is available in the separate supplementary file.]))}
  }
}
