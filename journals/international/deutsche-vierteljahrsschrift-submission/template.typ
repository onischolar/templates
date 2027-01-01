#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:1cm))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let de=meta.lang_code=="de"
  let msg(eng,ger)=if de{ger}else{eng}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{[#numbering("I.",..n.pos())#linebreak()]}else{none})
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:it=>{if it.numbering!=none{set block(above:2*20.7pt,below:20.7pt);it}else{it}}
  show heading:set align(left)
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set heading(numbering:none)
  set footnote(numbering:"1")
  set footnote.entry(gap:2pt,clearance:10pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:msg([Fig.],[Abb.]))
  show figure.where(kind:table):set figure(supplement:msg([Table],[Tab.]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set par(leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:.5pt)
  let table-body(body)=context{
    let owner=here();let tc=counter("dvjs-table-note");tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{let mark=numbering("a",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<dvjs-table-note>#super(mark)]}
      }
      body
    }
    context{
      let entries=query(<dvjs-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<dvjs-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let marked-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let xs=c.at("children",default:())
    if c.has("body"){xs.push(c.body)}
    xs.map(marked-alt).flatten()
  }
  show:oni-figures.with(layout:p=>{
    let full-caption={p.words;if p.number==none{p.captions}else{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}}
    let group=de and mode in ("main","complete") and p.kind==image and p.number!=none and not number-text(p.number).contains(" S")
    if p.above{full-caption;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{
      v(4pt,weak:true)
      if group{
        strong(p.number)
        [#metadata((num:p.number,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<dvjs-caption>]
      }else{full-caption}
    }
    if not group{if p.note!=none{block(p.note)};p.footnotes}
  })
  let sect(title,key)=if available(key){heading(numbering:none,outlined:false,title);s(key);parbreak()}
  let title(title-note:false)={
    block(width:100%,sticky:true,[#text(size:12pt,weight:"bold",meta.title)#if title-note and available(safe("source-note")){footnote(s(safe("source-note")))}])
    if has(g("translated_title")){block(width:100%,text(lang:if de{"en"}else{"de"},g("translated_title")))}
  }
  let units(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let identity(details:true)=if named{
    for a in authors{
      block(width:100%,[#a.name#if a in marked or (marked.len()==0 and a==fallback){[ (#msg("corresponding author","Korrespondierende Person"))]}. #(units(a)+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")])
    }
    if details{sect(msg("Contact details","Kontaktdaten"),"contact-details");sect(msg("Author note","Autorennotiz"),"author-note")}
  }
  let title-page()={
    title(title-note:true);identity()
    if named{sect(msg("Acknowledgements","Danksagung"),"acknowledgements");sect(msg("Author contributions","Autorenbeiträge"),"author-contributions")}
  }
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if keys.any(available){heading(numbering:none,outlined:false,msg("Abstract","Zusammenfassung"));for k in keys{if available(k){s(k);parbreak()}}}
    if available("translated-abstract"){heading(numbering:none,outlined:false,msg("Zusammenfassung","Abstract"));set text(lang:if de{"en"}else{"de"});s("translated-abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#msg("Keywords","Schlüsselwörter"): #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    let ks=((msg("Funding","Förderung"),"funding"),(msg("Competing interests","Interessenkonflikt"),"competing-interests"),(msg("Ethical approval","Ethikvotum"),"ethics"),(msg("Consent","Einwilligung"),"consent"),(msg("Data availability","Datenverfügbarkeit"),"data-availability"),(msg("Materials availability","Materialverfügbarkeit"),"materials-availability"),(msg("Code availability","Codeverfügbarkeit"),"code-availability"))
    if has(s("body")) or ks.any(x=>available(safe(x.at(1)))){
      heading(numbering:none,outlined:false,msg("Declarations","Erklärungen"))
      for (label,k) in ks{
        if available(safe(k)){sect(label,safe(k))}else if k=="competing-interests"{heading(level:2,numbering:none,outlined:false,label)}
      }
    }
    if not named{sect(msg("Author contributions","Autorenbeiträge"),safe("author-contributions"))}
  }
  let refs(force:false)={
    let entries=s("bib_entries")
    let full=force or mode=="complete" or g("reference_list",d:"notes")=="bibliography"
    if available("bib_manual") or (full and has(entries)){
      heading(numbering:none,outlined:false,msg("References","Literaturverzeichnis"))
      if available("bib_manual"){s("bib_manual");parbreak()}
      if full and has(entries){oni-bib-default(mode:"hanging",entries:entries,hanging-indent:16pt,leading:1.8pt,entry-spacing:3pt)}
    }
    if not full and has(entries){for e in entries{if e.target!=none{[#metadata(none)#label(e.target)]}}}
  }
  let appendix()=if available("appendix"){heading(numbering:none,outlined:false,msg("Appendix","Anhang"));s("appendix")}
  let captions()=context{
    let rows=query(<dvjs-caption>).map(x=>x.value)
    if rows.len()>0{
      heading(numbering:none,outlined:false,msg("Figure captions","Abbildungslegenden"))
      for r in rows{block([#strong(r.num) #r.title]);if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};r.footnotes}
    }
  }
  let supplement()={
    title();block([Deutsche Vierteljahrsschrift für Literaturwissenschaft und Geistesgeschichte]);identity(details:false)
    heading(numbering:none,outlined:false,msg("Supplementary material","Onlinematerial"))
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("supplement");sect(msg("Supplementary captions","Legenden zum Onlinematerial"),"supplementary-caption")
  }
  let cover()={title();if named{sect(msg("Cover letter","Begleitschreiben"),"cover-letter")}}
  let only-art(input)=if has(input){
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplement();refs(force:true);return}
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f);let body=if p==none{f.body}else{p.body}
          let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          let alts=marked-alt(body).filter(a=>has(a) and a!=number-text(title))
          pdf.artifact([#metadata((body:body,alt:alts,title:title))<dvjs-art>])
        }
      }
      show table:none
      show footnote.entry:none
      show image:i=>pdf.artifact([#metadata((body:i,alt:marked-alt(i).filter(has),title:none))<dvjs-art>])
      show text:none
      show raw:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("body","figures","appendix"){only-art(s(k))}})
    }
    context{for (i,r) in query(<dvjs-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let alt=if r.alt.len()>0{r.alt.join("; ")}else if has(r.title){number-text(r.title)}else{msg("Figure","Abbildung")}
      set image(alt:alt)
      r.body
    }}
    return
  }
  title-page();abstract()
  let ai()=sect(msg("AI use declaration","Erklärung zur KI-Nutzung"),safe("ai-declaration"))
  let b=s("body")
  let items=if has(b){b.at("children",default:(b,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Methoden],[Methode],[Material und Methoden],[Materials and Methods],[METHODS]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
  if stop==none{ai()}
  s("figures");s("tables");appendix();sect(msg("Additional notes","Weitere Anmerkungen"),"notes")
  declarations();refs();captions()
  sect(msg("Additional figure captions","Weitere Abbildungslegenden"),"figure-legends")
  sect(msg("Table notes","Tabellenlegenden"),"table-legends")
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{sect(msg("Supplementary captions","Legenden zum Onlinematerial"),"supplementary-caption")}
  }
  if named and mode=="complete" and available("cover-letter"){pagebreak(weak:true);cover()}
}
