#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let lead=15.6pt
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:21.6pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true):oni-raw-block
  set math.equation(numbering:"(1)")
  let local(k)={
    let fr=(
      "Acknowledgments":"Remerciements",
      "Author contributions":"Contributions des auteurs",
      "Statements and Declarations":"Déclarations",
      "Ethical considerations":"Considérations éthiques",
      "Consent to participate":"Consentement à participer",
      "Consent for publication":"Consentement à la publication",
      "Declaration of conflicting interest":"Déclaration de conflits d’intérêts",
      "Funding statement":"Financement",
      "Data availability":"Disponibilité des données",
      "Trial registration":"Enregistrement de l’essai",
      "AI use statement":"Déclaration d’utilisation de l’IA",
      "Cover letter":"Lettre de soumission",
      "Supplementary material":"Matériel supplémentaire",
      "Dataset overlap":"Chevauchement des données",
      "Methods":"Méthodes",
      "Appendix":"Annexe",
      "Address":"Adresse",
      "Email":"Courriel",
      "Telephone":"Téléphone",
      "Word count":"Nombre de mots",
      "Not applicable":"Non applicable",
    )
    let de=(
      "Acknowledgments":"Danksagung",
      "Author contributions":"Autorenbeiträge",
      "Statements and Declarations":"Erklärungen",
      "Ethical considerations":"Ethische Erwägungen",
      "Consent to participate":"Einwilligung zur Teilnahme",
      "Consent for publication":"Einwilligung zur Veröffentlichung",
      "Declaration of conflicting interest":"Interessenkonflikte",
      "Funding statement":"Förderung",
      "Data availability":"Datenverfügbarkeit",
      "Trial registration":"Studienregistrierung",
      "AI use statement":"Erklärung zur KI-Nutzung",
      "Cover letter":"Begleitschreiben",
      "Supplementary material":"Ergänzendes Material",
      "Dataset overlap":"Datenüberschneidung",
      "Methods":"Methoden",
      "Appendix":"Anhang",
      "Address":"Adresse",
      "Email":"E-Mail",
      "Telephone":"Telefon",
      "Word count":"Wortzahl",
      "Not applicable":"Nicht zutreffend",
    )
    if meta.lang_code=="fr"{fr.at(k,default:k)}else if meta.lang_code=="de"{de.at(k,default:k)}else{k}
  }
  let field(k,v)=if has(v){block(width:100%,[#strong(local(k)+":") #v])}
  let section(label,k)=if has(s(k)){heading(numbering:none,local(label));s(k);parbreak()}
  let title-block(t:title)=if has(t){
    block(width:100%,below:lead,sticky:true,align(center,strong(t)))
  }
  let ident()=if authors.len()>0{
    set par(first-line-indent:0pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(width:100%,units.join("; "))}
      if a.at("corresponding",default:false){block[Corresponding author]}
      for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){field(label,v)}
    }
    if has(g("word_count")){field("Word count",g("word_count"))}
  }
  let notice(en,zh,tw,fr,de)={
    let lng=meta.at("lang",default:"en-US")
    block(width:100%,above:lead,below:lead,text(style:"italic",if lng in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else if meta.lang_code=="fr"{fr}else if meta.lang_code=="de"{de}else{en}))
  }
  let disclosures()={
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    heading(numbering:none,local("Statements and Declarations"))
    for (label,k) in (("Ethical considerations", "ethics"), ("Consent to participate", "consent-participate"), ("Consent for publication", "consent-publication"), ("Declaration of conflicting interest", "conflicts"), ("Funding statement", "funding"), ("Data availability", "data-availability"),){
      heading(level:2,numbering:none,local(label))
      if has(s(k)){s(k)}
      else if k=="conflicts" and g("conflict_status",d:"unspecified")=="none"{if meta.lang_code=="fr"{[Les auteurs déclarent n’avoir aucun conflit d’intérêts potentiel concernant la recherche, la rédaction ou la publication de cet article.]}else if meta.lang_code=="de"{[Die Autoren erklären, dass keine potenziellen Interessenkonflikte im Zusammenhang mit der Forschung, der Autorenschaft oder der Veröffentlichung dieses Artikels bestehen.]}else{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}}
      else if k=="funding" and g("funding_status",d:"unspecified")=="none"{if meta.lang_code=="fr"{[Cette recherche n’a reçu aucun financement spécifique.]}else if meta.lang_code=="de"{[Diese Forschung erhielt keine spezifische Förderung.]}else{[This research received no specific funding.]}}
      else if k=="ethics" and g("ethics_status",d:"unspecified")=="none"{if meta.lang_code=="fr"{[Une approbation éthique n’était pas requise.]}else if meta.lang_code=="de"{[Ein Ethikvotum war nicht erforderlich.]}else{[Ethical approval was not required.]}}
      else {local("Not applicable")}
      parbreak()
    }
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none,if meta.lang_code=="de"{[Zusammenfassung]}else if meta.lang_code=="fr"{[Résumé]}else{[Abstract]})
      block(width:100%,{set par(first-line-indent:0pt);s("abstract")})
      parbreak()
    }
    if has(s("abstract-en")){heading(numbering:none)[Abstract];block(width:100%,{set text(lang:"en");set par(first-line-indent:0pt);s("abstract-en")});parbreak()}
    section("Trial registration","trial-registration")
    if meta.keywords_list.len()>0{
      block(width:100%,above:lead,below:lead,[#emph(if meta.lang_code=="de"{[Schlüsselwörter:]}else if meta.lang_code=="fr"{[Mots-clés :]}else{[Keywords:]}) #meta.keywords_list.join(", ")])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,if meta.lang_code=="de"{[Literaturverzeichnis]}else if meta.lang_code=="fr"{[Références]}else{[References]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:local("Appendix"))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{block(width:100%,sticky:true,[#local("Appendix") #numbering("A",counter(heading).at(h.location()).first())#if h.body!=text(local("Appendix")){[. #h.body]}])}
    }
    let nfmt(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:nfmt)
    set math.equation(numbering:n=>[(#nfmt(n))])
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){heading(local("Appendix"))}
    doc
  }
  let body-with-methods(extra) = {
    let material=s("body")
    if not has(extra){material}
    else{
      let nodes=if has(material){material.fields().at("children",default:(material,))}else{()}
      let depth(h)=if h.at("level",default:auto)==auto{h.at("depth",default:1)}else{h.level}
      let start=nodes.position(h=>if h.func()==heading{
        let name=lower(number-text(h.body))
        name.starts-with("method") or name.starts-with("méthod") or name.starts-with("material and method") or name.starts-with("materials and method") or name.starts-with("research method") or name.starts-with("research design")
      }else{false})
      if start==none{
        let stop=nodes.position(h=>if h.func()==heading{
          let name=lower(number-text(h.body))
          name.starts-with("result") or name.starts-with("résultat") or name.starts-with("ergebnis") or name.starts-with("finding") or name.starts-with("discussion") or name.starts-with("conclusion")
        }else{false})
        let split=if stop==none{nodes.len()}else{stop}
        nodes.slice(0,split).join()+heading(numbering:none,local("Methods"))+extra+nodes.slice(split).join()
      }else{
        let level=depth(nodes.at(start))
        let stop=range(start+1,nodes.len()).find(j=>nodes.at(j).func()==heading and depth(nodes.at(j))<=level)
        let split=if stop==none{nodes.len()}else{stop}
        nodes.slice(0,split).join()+extra+nodes.slice(split).join()
      }
    }
  }
  let titlepage()={
    title-block()
    if named{ident();disclosures()}
    section("AI use statement","ai-declaration")
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{
    title-block(t:local("Cover letter"));title-block();if named{ident()};s("cover-letter");section("Dataset overlap","dataset-overlap")
  }
  else if mode=="supplement"{
    title-block(t:local("Supplementary material"));title-block();s("supplement");refs()
  }
  else{
    if mode=="review-copy" and named{
      titlepage()
      if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
    }
    title-block()
    if mode!="review-copy" and named{ident()}
    abstract()
    body-with-methods(if has(s("dataset-overlap")){parbreak();[#strong(local("Dataset overlap")+".") #s("dataset-overlap")];parbreak()})
    s("tables")
    s("figures")
    if named and mode!="review-copy" and (("acknowledgements", "author-contributions", "ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability",)).any(k=>has(s(k))){
      notice("Acknowledgments and author declarations are in the separate title page. Select “Separate title page” to export them.","致谢和作者声明在独立题名页，请选择“独立题名页”导出。","致謝和作者聲明在獨立題名頁，請選擇「獨立題名頁」匯出。","Les remerciements et déclarations figurent sur la page de titre séparée. Choisissez « Separate title page » pour l’exporter.","Danksagung und Erklärungen stehen auf dem separaten Titelblatt. Wählen Sie „Separate title page“ zum Exportieren.")
    }
    if mode!="review-copy" or not named{section("AI use statement","ai-declaration")}
    if not named{
      section("Ethical considerations","ethics-blind")
      section("Consent to participate","consent-participate-blind")
      section("Consent for publication","consent-publication-blind")
      section("Data availability","data-availability-blind")
    }
    refs()
    appendix()
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.","补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充材料」匯出。","Le matériel supplémentaire est soumis séparément. Choisissez « Supplementary material » pour l’exporter.","Ergänzendes Material wird separat eingereicht. Wählen Sie „Supplementary material“ zum Exportieren.")}
    }
    if has(s("cover-letter")) and named{
      if mode=="review-copy"{pagebreak(weak:true);section("Cover letter","cover-letter")}
      else{notice("The cover letter is a separate file. Select “Cover letter” to export it.","投稿信是独立文件，请选择“投稿信”导出。","投稿信為獨立檔案，請選擇「投稿信」匯出。","La lettre de soumission est un document séparé. Choisissez « Cover letter » pour l’exporter.","Das Begleitschreiben wird separat eingereicht. Wählen Sie „Cover letter“ zum Exportieren.")}
    }
  }
}
