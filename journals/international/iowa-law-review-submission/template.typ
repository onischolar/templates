#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()<=5{numbering(("I.","A.","1.","i.","a.").at(n.len()-1),n.last())}else{none}})
  set enum(numbering:"(1)")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):it=>align(center,smallcaps(it))
  show heading.where(level:2):it=>smallcaps(emph(it))
  show heading.where(level:4):set text(style:"italic")
  show outline.entry.where(level:2):set text(style:"italic")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let bio-note(a,i)=if named{
    let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
    let contact=(("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")).map(((label,k))=>{let v=a.at(k,default:"");if has(v){[#label: #v]}else{none}}).filter(has)
    if units.len()>0 or contact.len()>0 or (i==0 and ("contact-details","author-note","biography","acknowledgements","funding","conflicts","author-contributions","ai-declaration","ai-disclosure").any(available)){
      footnote(numbering:n=>"*"*(i+1))[#units.join("; ")#if contact.len()>0{[; #contact.join("; ")]}#if i==0{for (label,k) in (("Contact details","contact-details"),("Author note","author-note"),("Biography","biography"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions"),("AI statement","ai-declaration"),("AI disclosure","ai-disclosure")){if available(k){[#linebreak() #strong(label): #s(k)]}}}]
    }
  }
  let ident()=if named{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    if authors.len()>0{block(width:100%,align(center,authors.enumerate().map(((i,a))=>[#a.name#bio-note(a,i)]).join(" & ")))}
    counter(footnote).update(0)
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let body()=if available("body"){
    let c=s("body")
    for item in c.at("children",default:(c,)){
      if item.func()==heading and item.at("depth",default:1)==1 and lower(number-text(item.body)) in ("introduction","conclusion","conclusions"){
        let f=item.fields();let content=f.remove("body");f.insert("numbering",none)
        if "label" in f{let lab=f.remove("label");[#heading(..f,content)#lab]}else{heading(..f,content)}
      }else{item}
    }
  }
  let appendix()=if available("appendix"){
    context{
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);h}
      set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
      let c=s("appendix")
      if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
      c
    }
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()=if available("bib_manual"){
    heading(numbering:none,outlined:false)[Additional references]
    s("bib_manual")
  }
  if mode=="title"{title();ident();front();if named{public()}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public()}
  else{
    title()
    ident()
    front()
    if g("table_of_contents",d:true) and available("body"){outline(title:none,indent:auto);parbreak()}
    counter(heading).update(0)
    body()
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    public()
    manual()
    appendix()
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
    }
  }
}
