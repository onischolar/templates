#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout: parts=>{
    v(16mm)
    if parts.above{parts.words; parts.captions; parts.body}
    else{parts.body; parts.captions}
    if parts.note!=none{block(above:4pt,align(left,text(size:10pt,parts.note)))}
    parts.footnotes
    v(16mm)
  })
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let local=p("paper_language",default:"auto")
  let ka=if local=="auto"{meta.lang_code=="ka"}else{local=="ka"}
  let tr(k,e)=if ka{k}else{e}
  let school=tr("საქართველოს ტექნიკური უნივერსიტეტი","Georgian Technical University")
  let location=tr("თბილისი, 0175, საქართველო","Tbilisi, 0175, Georgia")
  let purpose=tr("წარმოდგენილია მაგისტრის აკადემიური ხარისხის მოსაპოვებლად","Presented for Obtaining the Academic Degree of Master")
  let faculty=p("faculty")
  let program=p("program")
  let code=p("qualification_code")
  let date=p("defense_date")
  let year=p("submission_year")
  let main-font=("Sylfaen",)+latin-serif
  let leading-body=9pt
  set document(title:meta.title,author:if candidate!=""{(candidate,)}else{()})
  set text(font:main-font,size:12pt,lang:if ka{"ka"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:38mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:none,numbering:none)
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  let center-line(c,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,c)))
  let signed(t,n)=block(width:100%,align(right,block(width:120mm,grid(columns:(1fr,48mm),align:left+bottom,column-gutter:2mm,[#t #if named{n}],line(length:48mm,stroke:.5pt)))))
  if named and p("cover_logo",default:"yes")=="yes" and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
  }else{v(20mm)}
  v(4mm)
  center-line(school,size:14pt,weight:"bold")
  v(12mm)
  if has(candidate){center-line(candidate)}
  v(22mm)
  center-line(meta.title,size:14pt)
  v(18mm)
  center-line(purpose)
  v(22mm)
  if has(program){center-line([#tr("სამაგისტრო პროგრამა","Master’s Program") – #program])}
  if has(code){center-line([#tr("შიფრი","Code") – #code])}
  v(1fr)
  center-line(school)
  center-line(location)
  if has(date){center-line(date)}
  v(15mm)
  pagebreak()
  set page(numbering:"1",number-align:bottom+right,footer-descent:34%,footer:context align(right,text(size:10pt,counter(page).display("1"))))
  counter(page).update(2)
  // Signature leaf (Annex 2): one original signature per required official.
  v(12mm)
  center-line(school)
  v(4mm)
  center-line([#faculty #tr("ფაკულტეტი","Faculty")])
  v(12mm)
  {
    set par(leading:4pt,spacing:7pt,justify:true)
    if ka{
      [ჩვენ, ხელისმომწერნი ვადასტურებთ, რომ გავეცანით #candidate მიერ შესრულებულ სამაგისტრო ნაშრომს დასახელებით: #meta.title და ვაძლევთ რეკომენდაციას საქართველოს ტექნიკური უნივერსიტეტის #faculty ფაკულტეტის საგამოცდო კომისიაში მის განხილვას მაგისტრის აკადემიური ხარისხის მოსაპოვებლად.]
    }else{
      [We, the undersigned, confirm that we have read the Master thesis performed by #candidate under the name #meta.title and recommend that it be reviewed by the Examination Commission of the Georgian Technical University, #faculty Faculty, for obtaining the academic degree of Master.]
    }
  }
  v(10mm)
  if has(date){align(right,[#tr("თარიღი:","Date:") #date])}
  v(12mm)
  signed(tr("ხელმძღვანელი","Supervisor"),p("supervisor"))
  v(13mm)
  signed(tr("რეცენზენტი","Reviewer"),p("reviewer"))
  v(13mm)
  signed(tr("ფაკულტეტის ხარისხის უზრუნველყოფის სამსახურის ხელმძღვანელი","Head of the faculty quality assurance service"),p("quality_head"))
  pagebreak()
  // Copyright leaf (Annex 3), signature is for the actual student to supply.
  center-line(school)
  v(7mm)
  if has(year){center-line(if ka{[საგამოცდო კომისიაში წარდგენილია #year წელს]}else{[It was submitted to the examination commission in #year]})}
  v(9mm)
  if has(candidate){center-line(candidate)}
  v(12mm)
  center-line(meta.title,size:14pt)
  v(9mm)
  center-line(school)
  center-line([#faculty #tr("ფაკულტეტი","Faculty")])
  v(9mm)
  center-line(purpose)
  v(7mm)
  if has(date){[#tr("სხდომის ჩატარების თარიღი","The date of conducting the session:") #date]}
  v(8mm)
  {
    set par(leading:2pt,spacing:6pt,justify:true)
    if ka{
      [„ინდივიდუალური პიროვნებების ან ინსტიტუტების მიერ ზემომოყვანილი დასახელების სამაგისტრო ნაშრომის გაცნობის მიზნით მოთხოვნის შემთხვევაში მისი არაკომერციული მიზნებით კოპირებისა და გავრცელების უფლება მინიჭებული აქვს საქართველოს ტექნიკური უნივერსიტეტს“.]
      parbreak()
      [„ავტორი ინარჩუნებს დანარჩენ საგამომცემლო უფლებებს და არც მთლიანი ნაშრომის და არც მისი ცალკეული კომპონენტების გადაბეჭდვა ან სხვა რაიმე მეთოდით რეპროდუქცია დაუშვებელია ავტორის წერილობითი ნებართვის გარეშე. ავტორი ირწმუნება, რომ ნაშრომში გამოყენებული საავტორო უფლებებით დაცულ მასალებზე მიღებულია შესაბამისი ნებართვა (გარდა იმ მცირე ზომის ციტატებისა, რომლებიც მოითხოვენ მხოლოდ სპეციფიურ მიმართებას ლიტერატურის ციტირებაში, როგორც ეს მიღებულია სამეცნიერო ნაშრომების შესრულებისას) და ყველა მათგანზე იღებს პასუხისმგებლობას“.]
    }else{
      [The Georgian Technical University is granted the right to copy and distribute the Master thesis for the purpose of familiarization with the thesis of the above title, for its non-commercial purposes upon request by individuals or institutions.]
      parbreak()
      [The author retains all remaining publishing rights, and neither the entire work nor its individual components may be reprinted or reproduced by any other method without the written permission of the author. The author claims that the appropriate permission has been obtained for the copyrighted materials used in the work (except for those small citations that require only specific references in the citation of the literature, as is accepted in the performance of scientific papers) and takes responsibility for all of them.]
    }
  }
  v(12mm)
  signed(tr("ავტორის ხელმოწერა","Author’s signature"),"")
  set par(first-line-indent:0pt,leading:leading-body,spacing:leading-body,justify:true)
  set heading(numbering:"1.1.1",supplement:tr([თავი],[Chapter]))
  show heading.where(level:2):set heading(supplement:tr([ქვეთავი],[Section]))
  show heading.where(level:3):set heading(supplement:tr([ქვეთავი],[Section]))
  show heading.where(level:4):set heading(supplement:tr([ქვეთავი],[Section]))
  show heading.where(level:5):set heading(supplement:tr([ქვეთავი],[Section]))
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:leading-body,spacing:leading-body,justify:false)
  show heading:set align(left)
  show heading:set block(sticky:true,above:7pt,below:9pt)
  show heading.where(level:1,numbering:"1.1.1"): h=>{
    pagebreak(weak:true)
    h
  }
  let section(title,body,listed:true,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,title)
      body
    }
  }
  let summary(t,content,lang)={
    section(t,{
      set text(lang:lang)
      set par(leading:2pt,spacing:2pt,justify:true)
      content
    },listed:true)
  }
  if named and has(s("dedication")){
    pagebreak(weak:true)
    align(center,s("dedication"))
  }
  if has(s("abstract")){summary(tr([რეზიუმე],[Resume]),s("abstract"),if ka{"ka"}else{"en"})}
  if has(s("abstract-en")){summary(if ka{[Resume]}else{[რეზიუმე]},s("abstract-en"),if ka{"en"}else{"ka"})}
  show figure.where(kind:image):set figure(supplement:tr([ნახაზი],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([ცხრილი],[Table]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption: c=>context block(width:100%,sticky:c.position==top,above:if c.position==bottom{4pt}else{0pt},below:if c.position==top{7pt}else{0pt},align(left,[#strong([#c.supplement #c.counter.display(c.numbering)])#c.separator#c.body]))
  set figure(gap:4pt)
  set table(align:left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([ფორმულა],[Equation]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  context{
    let targets=heading.where(outlined:true)
    if query(targets).len()>0{
      section(tr([შინაარსი],[Contents]),{
        set par(leading:2pt,spacing:8pt,justify:false)
        outline(title:none,target:targets,indent:1.2em)
      },listed:false)
    }
  }
  context{
    let tables=figure.where(kind:table)
    if query(tables).len()>0{
      section(tr([ცხრილების ნუსხა],[List of Tables]),{
        set par(leading:2pt,spacing:8pt,justify:false)
        outline(title:none,target:tables)
      })
    }
  }
  context{
    let drawings=figure.where(kind:image)
    if query(drawings).len()>0{
      section(tr([ნახაზების ნუსხა],[List of Drawings]),{
        set par(leading:2pt,spacing:8pt,justify:false)
        outline(title:none,target:drawings)
      })
    }
  }
  if has(s("abbreviations")){section(tr([გამოყენებული აბრევიატურების ნუსხა],[List of Abbreviations]),s("abbreviations"))}
  if has(s("glossary")){section(tr([ანბანური საძიებელი],[Alphabetical Index]),s("glossary"))}
  if named and has(s("acknowledgements")){section(tr([მადლიერების გვერდი],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){section(tr([შესავალი],[Introduction]),s("introduction"),owned-heading:true)}
  if has(s("body")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set par(first-line-indent:if ka{12pt}else{18pt})
    show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:17.5pt,below:9pt,sticky:true)
    show table.cell:set par(first-line-indent:0pt)
    s("body")
  }
  if has(s("conclusion")){section(tr([დასკვნა],[Conclusion]),s("conclusion"))}
  if has(s("bibliography")){
    section(tr([გამოყენებული ლიტერატურის ნუსხა],[List of Used Literature]),{
      set text(size:12pt)
      set par(leading:2pt,spacing:8pt,justify:false)
      render-bib(s("bibliography"))
    })
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:true,tr([დანართები],[Appendices]))
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:tr([დანართი],[Appendix]))
    s("appendix")
  }
}
