#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"original")
  let de=m("manuscript_language",default:"de")=="de"
  let L(g,e)=if de{g}else{e}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if de{"de"}else{"en"},region:if de{"DE"}else{"US"},top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  set figure(supplement:L([Abb.],[Fig.]))
  show figure.where(kind:table):set figure(supplement:L([Tab.],[Table]))
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  set table(inset:(x:5pt,y:4pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set par.line(numbering:if m("line_numbers",default:false) and mode in ("main","complete"){n=>text(size:7pt,str(n))}else{none},numbering-scope:"document")
  show footnote.entry:set par.line(numbering:none)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<dai-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<dai-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,strong(meta.title))}
    if has(m("translated_title")){block(width:100%,below:12pt,sticky:true,strong(m("translated_title")))}
  }
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{field(L([E-Mail (#a.name):],[Email (#a.name):]),a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""));field(L([Aktuelle Adresse (#a.name):],[Present address (#a.name):]),a.at("present_address",default:""))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){field(L([Korrespondenzautor:],[Corresponding author:]),a.name)}
      field(L([Korrespondenzadresse:],[Correspondence address:]),m("correspondence_address"));field(L([Telefon:],[Telephone:]),m("phone"))
    }
  }
  let firstpage()={
    title();signatures()
    field(L([Beitragsart:],[Article type:]),if kind=="review"{L([Übersicht],[Review article])}else{L([Originalarbeit],[Original research])})
    field(L([Zeichen einschließlich Leerzeichen:],[Characters including spaces:]),m("word_count"))
  }
  let abstract()={
    let p=(("abstract-background",[Ziel der Studie:],[Purpose:]),("abstract-methods",[Methodik:],[Methods:]),("abstract-results",[Ergebnisse:],[Results:]),("abstract-conclusions",[Schlussfolgerung:],[Conclusion:]))
    for alt in (false,true){
      let suffix=if alt{"-translated"}else{""}
      let german=if alt{not de}else{de}
      if has(s("abstract"+suffix)) or p.any(x=>has(s(x.first()+suffix))){
        heading(numbering:none,if german{[Zusammenfassung]}else{[Abstract]})
        if has(s("abstract"+suffix)){s("abstract"+suffix);parbreak()}
        for (k,g,e) in p{field(if german{g}else{e},s(k+suffix))}
      }
      if alt{field(if german{[Schlüsselwörter:]}else{[Keywords:]},m("translated_keywords"))}
      else if meta.keywords_list.len()>0{field(if german{[Schlüsselwörter:]}else{[Keywords:]},meta.keywords_list.join("; "))}
    }
  }
  let method-disclosures()={
    parbreak()
    field(L([Ethikvotum:],[Ethical approval:]),safe("ethics"));field(L([Einwilligung:],[Informed consent:]),safe("consent"));field(L([Studienregistrierung:],[Trial registration:]),safe("trial-registration"));field(L([KI-Nutzung:],[Use of AI:]),safe("ai-disclosure"))
  }
  let body()={
    let doc=s("body")
    let entries=(("introduction",L([Einleitung],[Introduction])),("methods",L([Material und Methoden],[Materials and Methods])),("results",L([Ergebnisse],[Results])),("discussion",L([Diskussion],[Discussion])),("conclusions",L([Schlussfolgerung],[Conclusion])))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{let x=lower(number-text(h.body));if x in ("introduction","einleitung"){"introduction"}else if x.contains("method"){"methods"}else if x in ("results","ergebnisse"){"results"}else if x in ("discussion","diskussion"){"discussion"}else if x in ("conclusion","conclusions","schlussfolgerung"){"conclusions"}else{none}}else{none}
    let seen=()
    for e in nodes{
      let k=key(e)
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and (has(s(j)) or j=="methods" and ("ethics","consent","trial-registration","ai-disclosure").any(x=>has(safe(x)))){heading(l);s(j);if j=="methods"{method-disclosures()};seen.push(j)}}}
      e
      if k!=none and k not in seen{s(k);if k=="methods"{method-disclosures()};seen.push(k)}
    }
    for (j,l) in entries{if j not in seen and (has(s(j)) or j=="methods" and ("ethics","consent","trial-registration","ai-disclosure").any(x=>has(safe(x)))){heading(l);s(j);if j=="methods"{method-disclosures()}}}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:f.body.at("alt",default:none)))<dai-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #L([wird separat eingereicht.],[is submitted separately.])])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<dai-art> #if not only and markers{[Unnumbered table / Tabelle ohne Nummer.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dai-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,legends:false)=context for (i,p) in query(<dai-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if legends {
      if label!=none{block(width:100%,label)}
      if p.translated!=none{block(p.translated)}
    }else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("dai-note").update(0)
      {
        show footnote:f=>{counter("dai-note").step();context{let v=counter("dai-note").get().first();let symbols=("*","†","‡","§","||","¶","**","††","‡‡");let n=if v<=symbols.len(){symbols.at(v - 1)}else{symbols.at(calc.rem(v - 1,symbols.len())) + str(calc.floor((v - 1)/symbols.len()) + 1)};[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<dai-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<dai-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body);block[#L([Alternativtext:],[Alt text:]) #if p.alt==none or p.alt=="" or p.alt==p.title{L([Nicht angegeben],[Not provided])}else{p.alt}]}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not legends{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,L([Literatur],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Anhang],[Appendix]))
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(L([Anhang],[Appendix]))}
    a
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,L([Zusatzmaterial],[Supplementary material]))
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplementary");if mode=="supplement"{refs()}
  }
  if mode=="first-page"{firstpage();abstract();if named{part("cover-letter",L([Begleitschreiben],[Cover letter]));part("reviewer-response",L([Antwort an Gutachter],[Response to reviewers]))}}
  else if mode=="figures"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(table)}
  else if mode=="figure-legends"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(image,legends:true);replay(table,legends:true);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else{
    if mode=="complete"{firstpage();abstract()}else if named{title();signatures()}
    capture({body();part("key-message",L([Kernbotschaft],[Key message]));s("tables");s("figures");appendix()});parbreak()
    if named{part("acknowledgements",L([Danksagung],[Acknowledgments]));part("author-contributions",L([Autorenbeiträge],[Author contributions]))}
    field(L([Förderung:],[Funding:]),safe("funding"));field(L([Interessenkonflikte:],[Conflict of interest:]),safe("conflict-of-interest"));field(L([Datenverfügbarkeit:],[Data availability:]),safe("data-availability"))
    refs()
    context if query(<dai-art>).len()>0 or has(s("figure-legends")){
      heading(numbering:none,L([Abbildungs- und Tabellenlegenden],[Figure and table legends]))
      replay(image,legends:true);replay(table,legends:true);s("figure-legends")
    }
    if mode=="complete"{
      context if query(<dai-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,L([Tabellen],[Tables]));replay(table)}
      context if query(<dai-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,L([Abbildungen],[Figures]));replay(image,graphics:true)}
    }
    if has(s("supplementary")){if mode=="complete"{pagebreak(weak:true);supp()}else{L([Zusatzmaterial wird separat eingereicht.],[Supplementary material is submitted separately.]);parbreak()}}
    if named and mode=="complete"{part("cover-letter",L([Begleitschreiben],[Cover letter]));part("reviewer-response",L([Antwort an Gutachter],[Response to reviewers]))}
  }
}
