#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let ga=m("language",d:"en")=="ga"
  let tr(en,ir)=if ga{ir}else{en}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[#tr("Table","Tábla") #counter(figure.where(kind:table)).display() #tr("(continued)","(ar lean)")]))
  })
  show: oni-figures
  let selected=m("degree",d:"Ph.D.")
  let degree=if selected=="Ph.D."{tr("Doctor of Philosophy","Dochtúir Fealsúnachta")}else if selected=="M.Phil."{tr("Master of Philosophy","Máistir Fealsúnachta")}else if selected=="M.A."{tr("Master of Arts","Máistir Ealaíon")}else if selected=="M.Sc."{tr("Master of Science","Máistir Eolaíochta")}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let size=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"1.5")=="2"{size*1.3}else{size*.725}
  let vol=m("volume_number")
  let vol-total=m("volume_total")
  let prefix=if has(vol) and has(vol-total){str(vol)+"-"}else{""}
  let page-num(..ns)=prefix+str(ns.pos().first())
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:size,lang:if ga{"ga"}else{"en"},region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:20mm,bottom:20mm),numbering:none,footer-descent:29%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  align(center,{
    set par(leading:6pt,spacing:6pt)
    v(.6fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:14pt,m("subtitle"))}
    if has(vol) and has(vol-total){parbreak();[#tr("Volume","Imleabhar") #vol #tr("of","as") #vol-total]}
    v(.7fr)
    if names.len()>0{strong([#names.join(", ")#if has(m("qualifications")){[, #m("qualifications")]}]);parbreak()}
    tr("A thesis submitted for the award of","Tráchtas curtha isteach don dámhachtain")
    if has(degree){parbreak();strong(degree)}
    v(.7fr)
    strong(tr("Dublin City University","Ollscoil Chathair Bhaile Átha Cliath"))
    if named and has(m("school")){parbreak();m("school")}
    v(.5fr)
    if named and has(m("supervisors")){[#tr("Supervisors:","Maoirseoirí:") #m("supervisors")]}
    if named and has(m("external_supervisors")){parbreak();[#tr("External supervisors:","Maoirseoirí seachtracha:") #m("external_supervisors")]}
    v(.65fr)
    if has(m("submission_date")){m("submission_date")}
    v(.35fr)
  })
  fresh()
  set page(numbering:page-num,number-align:center+bottom)
  let ai=m("ai_status",d:"unset")
  if named and (has(s("declaration")) or ai!="unset"){
    fresh()
    front-title(tr("Declaration","Dearbhú"))
    if has(s("declaration")){s("declaration")}
    if ai=="used"{
      parbreak()
      tr("I hereby certify that Generative Artificial Intelligence (Gen AI) tools have been used in the creation of the thesis as specified in the appendix.","Dearbhaím leis seo gur úsáideadh uirlisí Intleachta Saorga Giniúnaí (IS Gin) i gceapadh an tráchtais seo mar a shonraítear san aguisín.")
    }else if ai=="none"{
      parbreak()
      tr("I hereby certify that no Generative Artificial Intelligence (Gen AI) tools have been used in the creation of the thesis.","Dearbhaím leis seo nár úsáideadh uirlisí Intleachta Saorga Giniúnaí (IS Gin) i gceapadh an tráchtais seo.")
    }
    parbreak()
    if m("submission_stage",d:"examination")=="examination" and has(s("signature")){
      [#tr("Signed:","Sínithe:")]
      show image:set image(alt:"Candidate-provided signature image")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("signature")
    }else if m("submission_stage",d:"examination")=="final" and has(m("typed_signature")){
      [#tr("Signed:","Sínithe:") #m("typed_signature")]
    }
    if has(m("student_id")){parbreak();[#tr("ID No.:","Uimhir Aitheantais:") #m("student_id")]}
    if has(m("declaration_date")){parbreak();[#tr("Date:","Dáta:") #m("declaration_date")]}
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  context if query(heading.where(outlined:true)).len()>0 or has(s("whole-work-contents")){
    fresh()
    front-title(tr("Table of Contents","Clár na nÁbhar"),listed:false)
    set par(leading:0pt,spacing:0pt)
    if has(s("whole-work-contents")){s("whole-work-contents")}else{outline(title:none,target:heading.where(outlined:true),indent:1.5em)}
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  front(tr("List of Abbreviations","Liosta Giorrúcháin"),s("abbreviations"))
  context for (kind,label) in ((table,tr("List of Tables","Liosta Táblaí")),(image,tr("List of Figures","Liosta Fíoracha"))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh();front-title(label)
      set par(leading:0pt,spacing:0pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if named{front(tr("List of Publications","Liosta Foilseachán"),s("publications"))}
  if has(s("abstract")){
    fresh();front-title(tr("Abstract","Achoimre"))
    set par(leading:0pt,spacing:0pt)
    align(center,{
      if has(m("title")){strong(m("title"))}
      if names.len()>0{parbreak();names.join(", ")}
    })
    parbreak()
    s("abstract")
    if has(m("keywords")){parbreak();[*#tr("Keywords:","Eochairfhocail:")* #m("keywords")]}
  }
  if named{front(tr("Acknowledgements","Buíochas"),s("acknowledgements"));front(tr("Dedication","Tiomnú"),s("dedication"))}
  let ai-fields=(("ai-tools",tr("Tools","Uirlisí")),("ai-outputs",tr("Outputs","Aschuir")),("ai-prompts",tr("Prompts","Leideanna")),("ai-iterations",tr("Iterations","Atriallta")),("ai-reflection",tr("Critical Reflection","Machnamh Criticiúil")))
  let has-ai=ai-fields.any(x=>has(s(x.first())))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has-ai{
    fresh()
    counter(heading).update(0)
    set par(spacing:lead+size*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead+size,below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    show heading.where(level:2):set text(size:size,weight:"bold")
    show heading.where(level:3):set text(size:size,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure(supplement:tr("Table","Tábla"))
    show figure.where(kind:image):set figure(supplement:tr("Figure","Fíor"))
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,tr("References","Tagairtí"));render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")) or has-ai{
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{tr("Appendix ","Aguisín ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:tr("Appendix","Aguisín"))
      let groups=()
      let current=()
      if has(s("appendix")){
        for x in seq(s("appendix")){
          if major(x) and current.any(major){groups.push(current);current=()}
          current.push(x)
        }
        if current.len()>0{groups.push(current)}
      }
      if has-ai{
        let report=(heading(level:1,tr("Reporting of Gen AI Tool Use","Tuairisciú ar Úsáid Uirlisí IS Giniúnaí")),)
        for (k,label) in ai-fields{
          if has(s(k)){report.push(heading(level:2,label));report.push(s(k))}
        }
        groups.push(report)
      }
      for (i,group) in groups.enumerate(){
        fresh()
        {
          let letter=numbering("A",i+1)
          set page(numbering:(..ns)=>prefix+letter+"-"+str(ns.pos().first()),number-align:center+bottom)
          counter(page).update(1)
          if not group.any(major){heading(level:1,tr("Supplementary Material","Ábhar Forlíontach"))}
          for x in group{x}
        }
      }
    }
  }
}
