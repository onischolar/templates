#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let article-type=("article":"Article","comment-note":"Comment / Note","essay":"Essay","book-review":"Book Review").at(g("journal_section",d:"article"),default:"Article")
  let named=not meta.is_blind and mode in ("manuscript","complete","cover","cv")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()<=5{numbering(("I.","A.","1.","i.","a.").at(n.len()-1),n.last())}else{none}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"normal")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show image.where(alt:none):set image(alt:"Figure")
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt,clearance:12pt)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(outlined:false,bookmarked:false)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let section(l,k)=if present(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[, #units.join("; ")]}])
      let contact=(("Department","department"),("Location","location"),("Email","email"),("Phone","phone"),("Address","address"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")).map(((label,k))=>{let v=a.at(k,default:"");if has(v){[#label: #v]}else{none}}).filter(has)
      if contact.len()>0{block(contact.join("; "))}
    }
    section("Contact details","contact-details");section("Present address details","present-address")
  }
  let private()=if named{
    for (l,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Author note","author-note"),("Biography","biography")){section(l,k)}
  }
  let declarations()=for (l,k) in (("Competing interests","conflicts"),("Ethics / IRB approval","ethics"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(l,if named{k}else{k+"-blind"})}
  let front()={section("Abstract","abstract");if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}}
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }}
  let wc()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let cover()={
    block([Manuscript type: #article-type])
    section("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})
    section("Prior publication or forthcoming publication",if named{"prior-publication"}else{"prior-publication-blind"})
    section("Response time restrictions",if named{"response-time-restrictions"}else{"response-time-restrictions-blind"})
  }
  let main()={
    title();if named{identity();wc();pagebreak(weak:true)}else{wc()}
    front()
    s("body");s("tables");s("figures")
    section("Additional notes","notes")
    if present("bib_manual"){section("Author-supplied references","bib_manual")}
    declarations();private();appendix()
    section("Figure captions","figure-legends");section("Table notes","table-legends")
    if mode=="complete"{cover();if named{section("Curriculum vitae","curriculum-vitae")}}
    else{
      if (if named{("cover-letter","prior-publication","response-time-restrictions")}else{("cover-letter-blind","prior-publication-blind","response-time-restrictions-blind")}).any(present){block([Cover letter and related information are supplied separately.])}
      if named and present("curriculum-vitae"){block([Curriculum vitae is supplied separately.])}
    }
  }
  if mode=="cover"{title();if named{identity()};cover()}
  else if mode=="cv"{title();if named{identity();section("Curriculum vitae","curriculum-vitae")}}
  else{main()}
}
