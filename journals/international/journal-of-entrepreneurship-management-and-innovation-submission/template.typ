#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:10pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let section(label,k)=if available(k){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title-block()=if has(g("title")){block(width:100%,below:10pt,align(center,text(size:16pt,weight:"bold",g("title"))))}
  let text-field(label,value)=if has(value){block([#strong(label): #value])}
  let units(a)=a.at("affiliation_list",default:())
  let field(a,k)=a.at(k,default:"")
  let unit-field(a,k)=units(a).map(v=>v.at(k,default:"")).filter(has).dedup().join("; ")
  let institution(a)=units(a).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup().join("; ")
  let author-table()=if named and authors.len()>0{
    set text(size:10pt)
    set par(justify:false,leading:1.5pt,spacing:2pt)
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=if selected.len()==0{authors.find(a=>has(field(a,"email")))}else{none}
    table(columns:(1fr,2fr,1.5fr,2.5fr,2.8fr,1.4fr,2.5fr,2fr,1.5fr),stroke:.5pt,inset:3pt,
      table.header(..([Order],[Full name],[Department / Unit],[Institution],[Full postal address],[Country],[Institutional email],[ORCID iD],[Corresponding author])),
      ..authors.enumerate().map(((i,a))=>(str(i+1),a.name,if has(field(a,"department")){field(a,"department")}else{unit-field(a,"department")},institution(a),if has(field(a,"address")){field(a,"address")}else{unit-field(a,"address")},if has(field(a,"country")){field(a,"country")}else{unit-field(a,"country")},field(a,"email"),field(a,"orcid"),if a.at("corresponding",default:false) or (fallback!=none and fallback==a){[Yes]}else{[No]})).flatten())
  }
  let title-page()={
    set par(justify:false)
    block(width:100%,align(center,strong[Title page]))
    text-field("Manuscript title",g("title"));text-field("Article type",g("article_type"));if named{text-field("Submission date",g("submission_date"))}
    if named{
      if authors.len()>0{heading(numbering:none)[Authors and institutional affiliations];author-table()}
      section("Biographical notes","author-bios");section("Author note","author-note");
      section("Funding information","funding");section("Conflict of interest","conflicts");section("Acknowledgments","acknowledgements")
    }
  }
  let declarations()={
    for (label,k) in (("Author contributions","author-contributions"),("Ethics approval or exemption","ethics"),("Consent to participate","consent"),("Consent to publish identifiable information","consent-to-publish"),("Data availability","data-availability"),("Code availability","code-availability"),("AI disclosure","ai-declaration")){section(label,safe(k))}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let declaration-form()={
    set par(justify:false)
    block(width:100%,align(center,strong[Declaration by authors]))
    text-field("Manuscript title",g("title"));if named{text-field("Manuscript ID",g("manuscript_id"));text-field("Date of submission",g("submission_date"))}
    if named {
      for (label,k) in (("Originality and exclusive submission","declaration-originality"),("Prior dissemination and overlap","prior-dissemination"),("Authorship eligibility and approval","declaration-authorship"),("Research integrity","declaration-integrity"),("Funding","funding"),("Conflict of interest","conflicts"),("Ethics approval or exemption","ethics"),("Consent to participate","consent"),("Consent to publish identifiable information","consent-to-publish"),("Privacy and data protection","declaration-privacy"),("Data availability","data-availability"),("Code availability","code-availability"),("AI disclosure","ai-declaration"),("Copyright and permissions","declaration-permissions"),("Editorial checks","declaration-editorial-checks"),("Final confirmation","declaration-final-confirmation"),("CRediT Author Contributions","author-contributions")){section(label,k)}
      let a=authors.find(a=>a.at("corresponding",default:false));if a==none{a=authors.find(a=>has(field(a,"email")))};if a!=none{text-field("Corresponding author",a.name)}
      block(above:20pt,[Corresponding author signature: #line(length:9cm)])
      block(above:20pt,[Date of signing: #line(length:4cm)])
    }
  }
  let appendix()={
    let material=s("appendix");if not has(material){return}
    let parts=if material.has("children"){material.children}else{(material,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())) {
      let letter=numbering("A",i+1);let start=if i==0{0}else{cuts.at(i)};let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {set figure(numbering:n=>numbering("A1",i+1,n));set math.equation(numbering:n=>[(#numbering("A1",i+1,n))]);set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")});show heading.where(level:1):h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]));if cuts.len()==0{heading(level:1,[Appendix])};parts.slice(start,end).join()}
    }
  }
  let body-with-ai()={
    let b=s("body");let key=safe("ai-methods");if not available(key){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()};let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODOLOGY],[Methodology],[Materials and Methods]));let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  if mode=="title"{page(paper:"a4",flipped:true,margin:25mm,title-page())}
  else if mode=="declaration"{set page(margin:25mm);declaration-form()}
  else if mode=="supplement"{title-block();block([Journal of Entrepreneurship, Management and Innovation — Supplementary information]);if named{author-table()};set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");refs()}
  else{
    if mode=="complete" and named{page(paper:"a4",flipped:true,margin:25mm,title-page())}
    title-block();if named and mode!="complete"{if authors.len()>0{block(align(center,authors.map(a=>a.name).join(", ")));for a in authors{if has(institution(a)){block(align(center,institution(a)))}}}}
    text-field("JEL codes",g("jel_codes"));text-field("Word count",g("word_count"))
    let abs=(("Purpose","abstract-purpose"),("Methodology","abstract-methodology"),("Findings","abstract-findings"),("Implications for theory and practice","abstract-implications"),("Originality and value","abstract-originality"))
    if available("abstract") or abs.any(x=>available(x.at(1))){block(width:100%,align(center,strong[Abstract]));if available("abstract"){s("abstract");parbreak()};for (label,k) in abs{if available(k){block([#emph(label): #s(k)])}}}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    body-with-ai();s("tables");s("figures");if named and mode!="complete"{section("Acknowledgments","acknowledgements");section("Funding information","funding");section("Conflict of interest","conflicts");section("Biographical notes","author-bios");section("Author note","author-note")};if not named{section("Conflict of interest","conflicts-blind")};declarations();refs();appendix()
    if mode=="complete"{section("Supplementary information","supplement");if named{for (label,k) in (("Originality and exclusive submission","declaration-originality"),("Prior dissemination and overlap","prior-dissemination"),("Authorship eligibility and approval","declaration-authorship"),("Research integrity","declaration-integrity"),("Privacy and data protection","declaration-privacy"),("Copyright and permissions","declaration-permissions"),("Editorial checks","declaration-editorial-checks"),("Final confirmation","declaration-final-confirmation")){section(label,k)}}}else{if available("supplement"){block([Supplementary information is supplied separately.])}}
  }
}
