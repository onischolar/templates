#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let key(k)=if named{k}else{k+"-blind"}
  let lead=1.8pt
  let paper=meta.at("paper_size",default:"a4")
  let end=meta.at("artwork_at_end",default:false)
  let short=meta.at("short_title",default:"")
  let words=if has(meta.title){meta.title.split(" ")}else{()}
  let len=range(1,words.len()+1).filter(i=>words.slice(0,i).join(" ").len() <= 50).last(default:1)
  let short=if has(short){short}else{words.slice(0,calc.min(len,words.len())).join(" ")+(if len < words.len(){"…"}else{""})}
  let running=if named{meta.at("running_author",default:"")}else{""}
  let running=if has(running){running}else if authors.len()>0{authors.map(a=>a.name.split(" ").last()).join(", ")}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:paper,margin:if paper=="us-letter"{(x:1in,top:1.5in,bottom:.75in)}else{(x:1in,top:3.8cm,bottom:3.7cm)},numbering:"1",number-align:bottom+center,header:context{
    let pn=counter(page).get().first()
    pdf.artifact({
      set text(font:latin-sans,size:9pt)
      set par(first-line-indent:0pt)
      if pn==1 and mode in ("main","complete","title"){
        grid(columns:(auto,1fr),align:(left,right),image("logo.png",width:121pt,alt:"Human Technology"),text("ISSN 1795-6889   https://ht.csr-pub.eu"))
      }else if pn>1{align(right,if calc.rem(pn,2)==0{running}else{short})}
    })
  },header-ascent:12pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:0pt,justify:true,first-line-indent:(amount:.75cm,all:false))
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,align(center,upper(h.body)))
  show heading.where(level:2):set align(left)
  show heading.where(level:3):h=>pad(left:1cm,text(weight:"regular",h.body))
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  show table:set text(font:latin-sans,size:10pt)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(font:latin-sans,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  show figure.where(kind:"algorithm"):set par(leading:lead,spacing:6pt)
  show figure.where(kind:"algorithm"):set block(above:8pt,below:8pt)
  show figure.where(kind:"theorem").or(figure.where(kind:"proof")):set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  let table-content(body)=context{
    let start=here()
    let tc=counter("ht-table-note")
    tc.update(0)
    {
      show footnote:f=>{tc.step();context{let n=numbering("a",tc.get().first());[#super(n)#metadata((location:f.location(),mark:n,body:f.body))<ht-table-note>]}}
      body
    }
    context for m in query(selector(<ht-table-note>).after(start).before(here())){
      block(width:100%,text(font:latin-sans,size:9pt,[*Note.* #m.value.mark. #m.value.body]))
    }
  }
  show:oni-figures.with(layout:p=>{
    let cap=if p.number!=none{block(width:100%,sticky:p.above,align(center,text(font:latin-sans,size:10pt,[#strong([#p.number.]) #p.title])))}else{p.captions}
    p.words
    if p.above{cap;v(6pt,weak:true)}
    if p.kind==table{table-content(p.body)}else{p.body}
    if not p.above{v(6pt,weak:true);cap}
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(text(font:latin-sans,size:9pt,[*Note.* #p.note]))}
    p.footnotes
  })
  let nc=counter("ht-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<ht-endnote>#link(label("ht-note-"+str(n)),super(str(n)))]
    }
  }
  let endnotes()=context{
    let entries=query(<ht-endnote>).map(m=>m.value)
    if entries.len()>0 or present("endnotes") or present("notes"){
      heading[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("ht-note-"+str(e.n))#e.n. #e.body])}
      s("endnotes");s("notes")
    }
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let title-info()={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:14pt,align(center,text(font:latin-sans,size:15pt,weight:"bold",upper(meta.title))))}
    if has(short){block(width:100%,below:8pt,align(center,text(font:latin-sans,size:11pt,short)))}
    if authors.len()>0{
      let cards=authors.map(a=>block(width:100%,align(center,{
        block(a.name)
        set text(size:11pt,style:"italic")
        for v in (units(a)+("department","location","orcid").map(k=>a.at(k,default:"")).filter(has)).dedup(){block(v)}
      })))
      grid(columns:if authors.len()==1{(1fr,)}else{(1fr,1fr)},gutter:8pt,..cards)
      v(10pt)
    }
  }
  let abstract()={
    set par(first-line-indent:0pt,justify:true)
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){pad(x:1cm,block(width:100%,text(size:11pt,[#text(font:latin-sans,style:"normal")[Abstract:] #emph(parts.filter(present).map(s).join([ ]))])))}
    if present("trial-registration"){pad(x:1cm,block([*Trial registration:* #s("trial-registration")]))}
    if meta.keywords_list.len()>0{pad(x:1cm,block(width:100%,above:8pt,text(size:11pt,[#text(font:latin-sans)[Keywords:] #emph(meta.keywords_list.join("; "))])))}
  }
  let author-note()={
    set par(first-line-indent:0pt)
    let fields=(("Author note","author-note"),("Prior presentation","source-note"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflict of interest","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Code availability","code-availability"),("Materials availability","materials-availability"),("Human and animal research compliance","human-animal-compliance"))
    let actual=fields.filter(p=>present(key(p.last())))
    if actual.len()>0{
      heading[Author's note]
      for (t,k) in actual{if k=="author-note"{s(key(k))}else{block([*#t.* #s(key(k))])}}
    }
    if named{
      let a=authors.find(a=>a.at("corresponding",default:false))
      let a=if a!=none{a}else{authors.find(a=>has(a.at("email",default:"")))}
      if a!=none or present("contact-details"){
        block(width:100%,above:8pt,text(size:10pt,{[All correspondence should be addressed to];if a!=none{parbreak();a.name;for v in units(a)+("department","location","address","email").map(k=>a.at(k,default:"")).filter(has){parbreak();v}};if present("contact-details"){parbreak();s("contact-details")}}))
      }
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:0pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let imp=items.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)).starts-with("implications"))
    let imp-end=if imp==none{none}else{range(imp+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth==1)}
    let imp-end=if imp==none{none}else if imp-end==none{items.len()}else{imp-end}
    let main=if imp==none{items}else{items.slice(0,imp)+items.slice(imp-end)}
    let mi=main.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","materials and methods","method","methodology"))
    let stop=if mi==none{none}else{range(mi+1,main.len()).find(i=>main.at(i).func()==heading and main.at(i).depth==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2)[AI use declaration];s(key("ai-declaration"));parbreak()}
    oni-run-in-headings({for (i,x) in main.enumerate(){if stop!=none and i==stop{ai()};x};if stop==none{ai()}},levels:(4,5))
    if imp!=none{items.slice(imp,imp-end).join();s("implications")}else if present("body") or present("implications"){let title=meta.at("implications_heading",default:"");heading(if has(title){title}else{[Implications for theory, application, or policy]});s("implications")}
    s("tables");s("figures")
  }
  let capture(input)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<ht-display>])
        block([#f.supplement #n appears after the references.])
      }else{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<ht-display>]);block([Table appears after the references.])}
    input
  }
  let displays()=context{
    for r in query(<ht-display>).map(m=>m.value){
      let cap=if r.n!=none{block(width:100%,sticky:true,align(center,text(font:latin-sans,size:10pt,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])))}else{[]}
      if r.kind==table{cap;table-content(r.body)}else{r.body;cap}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(text(font:latin-sans,size:9pt,[*Note.* #r.note]))}
      r.footnotes
    }
  }
  let appendix()=if present("appendix"){set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,align(center,[Appendix #counter(heading).display(h.numbering). #h.body]));s("appendix")}
  let supplement()={heading[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption")}
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material")
  let cover()=if named{section("Cover letter","cover-letter");section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material","reuse-material")}
  if mode=="title"{title-info();abstract();return}
  if mode=="cover"{title-info();cover();return}
  if mode=="supplement"{title-info();supplement();refs();return}
  title-info();abstract()
  if end{capture(body())}else{body()}
  endnotes();refs();author-note()
  if end{displays()}
  section("Figure legends","figure-legends");section("Table legends","table-legends")
  appendix()
  if mode=="complete"{if present("supplement") or present("supplementary-caption"){supplement()};if named{cover()}}
  else{if present("supplement") or present("supplementary-caption"){section("Supplementary material captions","supplementary-caption");block([Supplementary information accompanies the manuscript separately.])};if named and cover-fields.any(present){block([The cover letter accompanies the submission separately.])}}
}
