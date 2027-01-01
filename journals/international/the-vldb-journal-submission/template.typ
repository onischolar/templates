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
  let typ=meta.at("article_type",default:"research")
  let lead=2.5pt
  let venue="The VLDB Journal"
  let two=mode in ("main","complete")
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:6mm)
  set page(paper:"a4",columns:if two{2}else{1},margin:(left:42.12pt,right:calc.max(0pt,210mm - 42.12pt - 174mm),top:31.4mm,bottom:31.6mm),numbering:"1",number-align:top+left,header:context{
    let page-no=counter(page).get().first()
    let short=meta.at("short_title",default:"")
    set text(font:latin-serif.slice(4),size:8.5pt)
    if calc.even(page-no){[#counter(page).display("1")#h(1fr)#if named{people.map(a=>a.name).join(", ")}]}else{[#if has(short){short}#h(1fr)#counter(page).display("1")]}
  })
  set text(font:latin-serif.slice(4),size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:15pt)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8.5pt,top-edge:.8em,bottom-edge:0pt)
  show footnote.entry:set par(leading:2.4pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:8.5pt)
  show figure.caption:set par(leading:3.1pt,spacing:3.1pt)
  show table:set text(size:8.5pt)
  show table.cell:set par(leading:3.1pt,spacing:3.1pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("svjour-table-note").update(0)
    {
      show footnote:f=>{
        counter("svjour-table-note").step()
        context{let mark=numbering("a",counter("svjour-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<svjour-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<svjour-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:8.5pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<svjour-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:8.5pt,[#strong(p.number) #p.title]));if p.translated!=none{block(text(size:8.5pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    block(width:100%,below:9pt,text(size:17pt,weight:"bold",meta.title))
    let sub=meta.at("subtitle",default:"")
    if has(sub){block(width:100%,below:7pt,text(size:12pt,weight:"bold",sub))}
  }
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    if people.len()>0{
      block(width:100%,below:7pt,text(size:10pt,weight:"bold",people.map(a=>a.name).join(" · ")))
      for a in people{
        let details=units(a)+("department","location","address","email","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
        if corr(a){details.push("Corresponding author")}
        if details.len()>0{block(width:100%,text(size:8.5pt,[#a.name: #details.join("; ")]))}
      }
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations(interface:false)={
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication")){
      if interface{
        if k in ("conflicts","author-contributions"){section(label,key(k))}
      }else if not k in ("conflicts","author-contributions"){
        if k=="data-availability" and typ=="research"{heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
      }
    }
  }
  let abstract()={
    set par(first-line-indent:0pt,justify:true)
    let parts=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or parts.any(present){
      block(width:100%,{
        set text(size:10pt)
        set par(leading:2.5pt,first-line-indent:0pt)
        strong[Abstract ];s("abstract");parbreak()
        for k in parts{if present(k){s(k);parbreak()}}
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,text(size:8.5pt,[*Keywords:* #meta.keywords_list.join(" · ")]))}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter")}
  if mode=="cover"{title-page();cover();return}
  if mode=="declarations"{title();identity();declarations(interface:true);return}
  let overlap-label=if meta.at("overlap_type",default:"none")=="extended"{"Explanation of additional content"}else if meta.at("overlap_type",default:"none")=="resubmission"{"Previous manuscript revision explanation"}else{"Overlap and revision explanation"}
  if mode=="overlap"{title();identity();section(overlap-label,key("overlap-explanation"));return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let front()={
    set par(first-line-indent:0pt,justify:false)
    v(50pt)
    title();identity()
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
    abstract();v(12pt)
  }
  if two{
    context if measure(front(),width:174mm).height>175mm{
      {set page(columns:1);front()}
    }else{place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))}
    let k=key("source-note");if present(k){footnote(numbering:n=>"")[#s(k)]}
  }else{title-page();abstract()}
  section("List of symbols","symbols")
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={let safe=key("ai-declaration");if present(safe){heading(level:2,numbering:none)[AI use declaration];s(safe);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  if present(key("conflicts")) or present(key("author-contributions")){
    if mode=="complete"{declarations(interface:true)}else{block([Competing interests and author contributions are supplied through the submission system.])}
  }
  if present(key("overlap-explanation")){
    if mode=="complete"{section(overlap-label,key("overlap-explanation"))}else{block([The overlap and revision explanation accompanies the manuscript separately.])}
  }
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete" or not present("supplement"){section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if present("supplement"){if mode=="complete"{pagebreak(weak:true);title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}else{block([Supplementary material is supplied separately.])}}
}
