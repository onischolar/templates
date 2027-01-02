#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:(..nums)=>if nums.pos().len()<=3{numbering("1.1",..nums.pos())}else{""})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>emph([#h.body. ])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let chosen=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false) or (chosen.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let title-note(key)=if present(key){footnote(numbering:n=>"")[#s(key)]}
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let decl-pairs=(("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))
  let title-page()={
    title();identity()
    title-note(if named{"source-note"}else{"source-note-blind"})
    if named{
      heading(numbering:none)[Statements and Declarations]
      heading(numbering:none)[Competing interests]
      s("conflicts")
      section("Author contributions","author-contributions")
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Author note","author-note")
    }
  }
  let front()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let supplement()={
    title();identity();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");section("Supplementary material captions","supplementary-caption")
  }
  let cover()={title();identity();if named{if has(meta.at("preprint_link",default:"")){block([Preprint: #meta.preprint_link])};section("Cover letter","cover-letter")}}
  let portal()={title();identity();section("Competing interests",if named{"conflicts"}else{"conflicts-blind"});section("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"})}
  if mode=="cover-letter"{cover();return}
  if mode=="declarations"{portal();return}
  if mode=="title"{title-page();front();return}
  if mode=="supplement"{supplement();references();return}
  title-page()
  front();counter(footnote).update(0)
  let b=s("body")
  let items=if has(b){b.at("children",default:(b,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Materials & Methods],[Materials & methods]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  if stop!=none{
    oni-run-in-headings(items.slice(0,stop).join(),levels:(4,5,6))
    section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
    oni-run-in-headings(items.slice(stop).join(),levels:(4,5,6))
  }else{
    oni-run-in-headings(b,levels:(4,5,6))
    section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  s("figures");s("tables")
  if present("appendix"){
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    oni-run-in-headings(s("appendix"),levels:(4,5,6))
  }
  if not named or decl-pairs.slice(2).any(x=>present(if named{x.last()}else{x.last()+"-blind"})){heading(numbering:none)[Statements and Declarations]}
  if not named{section("Funding","funding-blind")}
  for (label,k) in decl-pairs{
    let key=if named{k}else{k+"-blind"}
    if k=="conflicts" and not named{heading(numbering:none,label);s(key);parbreak()}
    else if not named or k not in ("conflicts","author-contributions"){section(label,key)}
  }
  section("Additional notes","notes")
  references()
  if named and (present("cover-letter") or has(meta.at("preprint_link",default:""))){if mode=="complete"{pagebreak(weak:true);cover()}else{block([Cover letter and preprint information are supplied separately.])}}
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  if mode!="complete" or not present("supplement"){section("Supplementary material captions","supplementary-caption")}
  if present("supplement"){if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is supplied separately.])}}
}
