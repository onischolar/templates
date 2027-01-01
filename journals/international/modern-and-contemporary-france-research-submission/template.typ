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
  let venue="Modern & Contemporary France"
    set document(title:meta.title,author:people.map(a=>a.name))
  let fr=meta.lang_code.starts-with("fr")
  let L(en,fr-text)=if fr{fr-text}else{en}
  let lead=14.3pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:if fr{"fr"}else{"en"},region:if fr{"FR"}else{"GB"},top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set footnote(numbering:"1")
  let nc=counter("ens-endnote")
  show footnote:f=>{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,origin:f.location(),body:f.body))<ens-endnote>#link(label("ens-endnote-"+str(n)),super(str(n)))]
    }
  }
  let endnotes()=context{
    let entries=query(<ens-endnote>).map(m=>m.value)
    if entries.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("ens-endnote-"+str(e.n))#e.n. #e.body])}
      s("notes")
    }
  }
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:13pt,spacing:10pt)
  set figure(gap:5pt)
  show selector(figure.where(kind:"theorem")).or(figure.where(kind:"proof"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark")): it=>block(above:lead,below:lead,it)
  show figure.where(kind:"algorithm"): it=>{
    show line: l=>block(width:100%,above:6pt,below:6pt,l)
    block(above:lead,below:lead,it)
  }
  show raw.where(block:true):set block(above:lead,below:lead)
  show figure.where(kind:image):set figure(supplement:L([Figure],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:11pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("joee-table-note").update(0)
    {
      show footnote:f=>{
        counter("joee-table-note").step()
        context{let mark=numbering("a",counter("joee-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<joee-table-note>]}
      }
      body
    }
    context{for m in query(selector(<joee-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let local-title(x)=L(x,(
    "Ethics approval":"Approbation éthique","Informed consent":"Consentement éclairé","Trial registration":"Enregistrement de l’essai","Trial registry URL":"URL du registre",
    "Title note":"Note liminaire","Author note":"Note de l’auteur","Contact details":"Coordonnées","AI use declaration":"Déclaration d’utilisation de l’IA",
    "Funding":"Financement","Author contributions":"Contributions des auteurs","Competing interests":"Conflits d’intérêts","Data and supplementary material accessibility":"Disponibilité des données",
    "Consent for publication":"Consentement à la publication","Code availability":"Disponibilité du code","Notes on contributors":"Notes sur les auteurs",
    "Acknowledgements":"Remerciements","Cover letter":"Lettre d’accompagnement","Table legends":"Légendes des tableaux","Figure captions":"Légendes des figures",
    "Online Resource":"Ressources supplémentaires"
  ).at(x,default:x))
  let section(title,k)=if present(k){heading(numbering:none,local-title(title));s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,align(left,text(size:11pt,weight:"bold",meta.title)))}
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let identity()=if named{
    set align(left)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      block(width:100%,[#strong(a.name)#if has(a.at("degree",default:"")){[, #a.degree]}#if details.len()>0{[: #details.join("; ")]}])
      if has(a.at("note",default:"")){block(width:100%,a.note)}
    }
    let c=people.find(a=>a.at("corresponding",default:false))
    if c==none{c=people.find(a=>has(a.at("email",default:"")))}
    if c!=none{field([Corresponding author:],c.name);field([Email:],c.at("email",default:""));field([Telephone:],if has(meta.at("correspondence_phone",default:"")){meta.correspondence_phone}else{c.at("phone",default:"")})}
    field([Correspondence address:],meta.at("correspondence_address",default:""));section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,L([References],[Références]))
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:lead,entry-spacing:lead,hanging-indent:36pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abstract-block()={
    let en-abstract=s(if fr{"abstract-translated"}else{"abstract"})
    let fr-abstract=s(if fr{"abstract"}else{"abstract-translated"})
    if has(en-abstract){heading(numbering:none)[ABSTRACT];{set text(lang:"en",region:"GB");en-abstract};parbreak()}
    if has(fr-abstract){heading(numbering:none)[RÉSUMÉ];{set text(lang:"fr",region:"FR");fr-abstract};parbreak()}
  }
  let declarations()={
    section("AI use declaration",key("ai-declaration"))
    for (label,k) in (("Funding","funding"),("Author contributions","author-contributions"),("Competing interests","conflicts"),("Data and supplementary material accessibility","data-availability"),("Consent for publication","consent-publication"),("Code availability","code-availability")){section(label,key(k))}
    if named{section("Notes on contributors","biography")}
  }
  let ethics(k,nested:false)={
    for (label,field) in (("Ethics approval",key("ethics")),("Informed consent",key("consent")),("Trial registration",key("trial-registration")),("Trial registry URL",key("trial-registration-url"))){
      if present(field){heading(numbering:none,level:if nested{2}else{1},local-title(label));s(field);parbreak()}
    }
  }
  let manuscript-body()={
    set par(first-line-indent:0.5in,spacing:lead)
    set heading(numbering:none)
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    oni-run-in-headings({
      for (i,x) in items.enumerate(){
        if stop!=none and i==stop{ethics(key,nested:true)}
        x
      }
      if stop==none{ethics(key,nested:mi!=none)}
    },levels:(4,5))
  }
  let title-page()={
    title();identity();private-front();if not named{section("Title note","source-note-blind")}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())});counter(heading).update(0);set figure(numbering:n=>"A"+str(n));set math.equation(numbering:n=>"(A"+str(n)+")");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("appendix")}}
  let main-body()={manuscript-body();s("figures");s("tables")}
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gcan-art>])
        if not only{block(width:100%,L([\[#f.supplement #n about here\]],[\[#f.supplement #n près d’ici\]]))}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:L([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<gcan-art>]);if not only{L([Table appears at the end of the manuscript.],[Le tableau figure à la fin du manuscrit.]);parbreak()}}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gcan-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gcan-hidden-note>).any(m=>m.value==e.note.location()) and not query(<ens-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let art(kind,legends:false,break-first:true)=context{
    let items=query(<gcan-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if not legends and (break-first or i>0){pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if (kind==table or (kind==image and not legends)) and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{body-table(x.body)}else if not legends{align(center,x.body)}
      if kind==image and legends and cap!=none{block(width:100%,above:6pt,cap)}
      if legends or kind==table or (kind==image and not legends){if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
    }
  }
  if mode=="title"{set page(numbering:none);title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Competing interests","conflicts")};return}
  if mode in ("figures","tables"){capture({main-body();appendix()},only:true);art(if mode=="tables"{table}else{image},break-first:false);return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none,L([Online Resource],[Ressources supplémentaires]));set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");endnotes();references();return}
  title-page()
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*#L("Keywords:","Mots-clés :")* #meta.keywords_list.join(", ")])}
  if mode=="complete"{main-body()}else{capture(main-body())}
  if named{section("Acknowledgements","acknowledgements")}
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block(L([Cover letter is supplied separately.],[La lettre d’accompagnement est fournie séparément.]))}}
  declarations();endnotes();references()
  if mode=="complete"{appendix()}else{capture(appendix())}
  if mode=="complete"{section("Table legends","table-legends");section("Figure captions","figure-legends")}
  else{
    art(table)
    if present("table-legends"){section("Table legends","table-legends")}
    context{if query(<gcan-art>).any(m=>m.value.kind==image) or present("figure-legends"){pagebreak(weak:true);heading(numbering:none,L([Figure captions],[Légendes des figures]))}}
    art(image,legends:true);s("figure-legends")
  }
  if mode=="complete"{if present("supplement"){pagebreak(weak:true);section("Online Resource","supplement")}}
  else if present("supplement"){block(L([Online Resource supplementary material is supplied separately.],[Les ressources supplémentaires sont fournies séparément.]))}
}
