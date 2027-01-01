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
  let lead=4pt
  let two=mode in ("main","complete")
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:18pt)
  set page(width:210mm,height:280mm,columns:if two{2}else{1},margin:(left:15mm,right:15mm,top:10mm,bottom:12mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:9pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:13.6pt)
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:6pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:2):set text(size:9pt,style:"italic")
  show heading.where(level:3):set text(size:9pt,style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:7pt,top-edge:.8em,bottom-edge:0pt)
  show footnote.entry:set par(leading:2.4pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(leading:3.1pt,spacing:3.1pt)
  show table:set text(size:8pt)
  show table.cell:set par(leading:3.1pt,spacing:3.1pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  let body-table(body)=context{
    let start=here()
    counter("nm-table-note").update(0)
    {
      show footnote:f=>{
        counter("nm-table-note").step()
        context{let mark=numbering("a",counter("nm-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<nm-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<nm-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:8pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<nm-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:8pt,[#strong(p.number) #p.title]));if p.translated!=none{block(text(size:8pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(font:("Arial Narrow",)+latin-sans,size:18pt,weight:"regular",meta.title))}
  let identity()=if named{
    set text(size:10pt)
    set par(leading:13pt,spacing:0pt,first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    if people.len()>0{
      v(8pt)
      align(center,block(width:100%,text(size:10.5pt,weight:"bold",people.map(a=>{
        let signs=units(a).map(u=>str(all.position(x=>x==u)+1)).join(",")+(if corr(a){"*"}else{""})+(if a.at("equal_contribution",default:false){"†"}else{""})
        [#a.name#if signs!=""{super(signs)}]
      }).join([, ],last:[ and ]))))
    }
    for (i,u) in all.enumerate(){align(center,block(width:100%,text(size:10pt,[#super(str(i+1)) #u])))}
    for a in people{
      let details=("department","location","address","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{align(center,block(width:100%,[#a.name: #details.join("; ")]))}
      if has(a.at("email",default:"")){align(center,block(width:100%,[ #if corr(a){[*Corresponding email:* ]}#a.name: #a.email]))}
    }
    if people.any(a=>a.at("equal_contribution",default:false)){align(center,block([† These authors contributed equally to this work.]))}
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:9pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication")){
      if k in ("funding","conflicts") or (k=="data-availability" and typ in ("research","industrial","benchmark","brief")){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
    }
  }
  let abstract()={
    set par(first-line-indent:0pt,justify:true)
    let parts=("abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or parts.any(present){
      block(width:100%,inset:(x:5pt),{
        set text(size:9pt)
        set par(leading:4.3pt,first-line-indent:0pt)
        align(left,strong[Abstract:]);parbreak();s("abstract");parbreak()
        for k in parts{if present(k){s(k);parbreak()}}
        if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,inset:(x:5pt),text(font:("Arial Narrow",)+latin-sans,size:7.5pt,[*Keywords:* #meta.keywords_list.join(" · ")]))}
  }
  let title-page()={
    set page(paper:"a4",columns:1,margin:(x:31.75mm,y:25.4mm),numbering:none)
    set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:15.6pt,spacing:12pt,first-line-indent:0pt,justify:false)
    show heading:set text(size:15pt,weight:"bold")
    show heading.where(level:1):set text(size:15pt,weight:"bold")
    if has(meta.title){block(width:100%,below:18pt,align(center,text(size:20pt,weight:"bold",meta.title)))}
    if named{identity();section("Acknowledgements","acknowledgements");section("Author note","author-note");let k=key("source-note");if present(k){footnote(numbering:n=>"")[#s(k)]};section("Author contributions","author-contributions");if typ=="research" or present("data-availability"){heading(numbering:none)[Availability of Data and Material:];s("data-availability");parbreak()};section("Materials availability","materials-availability");section("Code availability","code-availability");heading(numbering:none)[Declarations];for (t,k) in (("Conflict of interest","conflicts"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication")){if k=="conflicts" or present(k){heading(numbering:none,t);s(k);parbreak()}}}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();return}
  if mode=="supplement"{title();block([Nanomanufacturing and Metrology]);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption");references();return}
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    title()
    abstract()
    if present("highlights"){set text(font:("Arial Narrow",)+latin-sans,size:7.5pt);block([*Highlights:*]);s("highlights")}
    v(6pt)
  }
  if two and named and (has(meta.title) or people.len()>0 or ("acknowledgements","author-contributions","data-availability","conflicts","funding","ethics","consent","source-note","author-note").any(present)){ {title-page()} }
  if two{
    context if measure(front(),width:180mm).height>150mm{ {set page(columns:1);front()} }else{place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))}
    if not named{let k=key("source-note");if present(k){footnote(numbering:n=>"")[#s(k)]}}
  }else{front()}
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
  references()
  if not named and ("funding-blind","conflicts-blind","author-contributions-blind","ethics-blind","consent-blind","data-availability-blind","materials-availability-blind","code-availability-blind","consent-publication-blind").any(present){declarations()}
  section("Additional figure legends","figure-legends");section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
