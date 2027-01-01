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
  let journal="Fractional Calculus and Applied Analysis"
  let lead=2pt
  set document(title:meta.title,author:people.map(a=>a.name))
  let shorten(v)=if v.split(" ").len()>7{v.split(" ").slice(0,7).join(" ")+"…"}else{v}
  let running-title=meta.at("short_title",default:"")
  let running-title=if has(running-title){running-title}else{shorten(meta.title)}
  let running-name=if named{meta.at("running_author",default:"")}else{""}
  let running-name=if has(running-name){running-name}else if people.len()>0{shorten(people.first().name)+(if people.len()>1{" et al."}else{""})}else{""}
  set page(paper:"a4",margin:(left:72pt,right:210mm - 72pt - 119mm,top:90pt,bottom:297mm - 90pt - 194mm),numbering:none,header-ascent:15pt,header:context{
    let n=counter(page).get().first()
    pdf.artifact({set text(font:("New Computer Modern",)+latin-serif,size:8pt);set par(first-line-indent:0pt)
      if n==1 and mode in ("main","complete","title"){
        [*Fract. Calc. Appl. Anal. manuscript No.* #meta.at("manuscript_number",default:"")]
      }else if n>1{
        grid(columns:(1fr,1fr),align:(left,right),if calc.rem(n,2)==1{running-title}else{str(n)},if calc.rem(n,2)==1{str(n)}else{running-name})
        line(length:100%,stroke:.35pt)
      }
    })
  })
  set text(font:("New Computer Modern",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:"1.1")
  set math.equation(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),n))
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:2pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("fcaa-table-note").update(0)
    {
      show footnote:f=>{
        counter("fcaa-table-note").step()
        context{let mark=numbering("a",counter("fcaa-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<fcaa-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<fcaa-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<fcaa-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){
    set par(first-line-indent:0pt)
    if mode in ("main","complete","title"){v(32pt);block(text(size:10pt,style:"italic",((research:"Original Paper",review:"Review Paper",short:"Short Paper").at(typ,default:"Original Paper"))))}
    block(width:100%,above:7pt,below:20pt,text(size:13pt,weight:"bold",meta.title))
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let selected=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let iscorr(a)=a in selected or (selected.len()==0 and a==fallback)
    if people.len()>0{
      block(width:100%,below:22pt,people.enumerate().map(((i,a))=>[#strong(a.name)#super(str(i+1))#if iscorr(a){super("*")}]).join([ · ]))
      let info={
        for (i,a) in people.enumerate(){
          let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
          let details=units+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
          block([#a.name#super(str(i+1))#if iscorr(a){super("*")}])
          if details.len()>0{block(details.join("; "))}
          if has(a.at("email",default:"")){block([E-mail: #a.email#if iscorr(a){[ #("* corresponding author")]}])}
          if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
        }
        if present("contact-details"){s("contact-details")}
      }
      if mode in ("main","complete","title"){place(bottom,float:true,clearance:8pt,block(width:100%,text(size:8pt,{set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt);line(length:25%,stroke:.4pt);info})))}else{info}
    }else{section("Contact details","contact-details")}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Human and animal research compliance","human-animal-compliance"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
      if k=="conflicts" or (typ in ("research","short") and k=="data-availability"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){block([*Abstract* #parts.filter(present).map(s).join([ ])]);parbreak()}
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    if has(meta.at("msc",default:"")){block([*Mathematics Subject Classification (2010):* #meta.at("msc")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Author note","author-note")}
  }
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material")
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material","reuse-material")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block(journal);identity();supplement();references();return}
  title-page();abstract()
  
  counter(footnote).update(0)
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=if k in ("sequence-accession","protein-accession"){k}else{key(k)}
        if present(field){heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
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
  if named{section("Acknowledgments","acknowledgements")}
  if (present("body") or present("abstract")){declarations()}
  references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and cover-fields.any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
