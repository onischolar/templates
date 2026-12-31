#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let kind=meta.at("article_type",default:"research")
  let mode=meta.at("export_part",default:"manuscript")
  let gr=false
  let T(en,el)=if gr{el}else{en}
  let F=T("Fig.","Εικ.")
  let TB=T("Table","Πίνακας")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if mode=="manuscript" and meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show heading:set block(sticky:true,above:27.6pt,below:15.6pt)
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:7pt,below:7pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#T("Appendix","Παράρτημα") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(name,body,numbered:false)=if has(body){heading(level:1,numbering:if numbered{"1.1."}else{none},name);body}
  let authors()=if not meta.is_blind and au.len()>0{
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    for (i,a) in au.enumerate(){
      if i>0{[, ]}
      a.name
      let x=a.at("affiliation",default:"")
      if has(x){super(str(af.position(v=>v==x)+1))}
    }
    parbreak()
    for (i,x) in af.enumerate(){[#super(str(i+1)) #x];parbreak()}
  }
  let contact()=if not meta.is_blind{
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
      [*#T("Correspondence","Αλληλογραφία"):* #a.name, #a.email]
      parbreak()
    }
    if has(p("contact_address")){p("contact_address");parbreak()}
  }
  let appendix()=if has(s("appendix")){
    heading(level:1,numbering:none,T("Appendices","Παραρτήματα"))
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let capture(body,only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:nr))<end-parts>])
        if not only{
          if f.kind==image{align(left,[#F #nr — see the illustration and legend at the end.])}
          else{align(left,[#TB #nr — see the table at the end.])}
        }
      }else if not only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<end-parts>#if not only{align(left,[Unnumbered table — see the table at the end.])}])
    if only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<pjvs-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  set footnote.entry(separator:[]) if mode=="legends"
  show footnote.entry:e=>context{if mode=="manuscript" or not query(<pjvs-source-note>).any(m=>m.value==e.note.location()){e}}
  if mode!="manuscript"{
    strong(meta.title)
    parbreak()
    capture({s("introduction");s("body");s("conclusion");appendix();s("tables");s("figures")},only:true)
  }else{
  if kind=="review"{
    field("Summary",s("review-summary"))
    if not meta.is_blind{field("Previous publications",s("review-experience"))}
    if has(s("review-summary")) or (not meta.is_blind and has(s("review-experience"))){pagebreak(weak:true)}
  }
  if kind!="review" and (has(s("review-summary")) or (not meta.is_blind and has(s("review-experience")))){[The review summary and previous publications appear in Review article mode.];parbreak()}
  strong(meta.title)
  parbreak()
  authors()
  contact()
  field("Abstract",s("abstract"))
  if meta.keywords_list.len()>0{parbreak();[*Key words:* #meta.keywords_list.sorted().join(", ")]}
  capture({field("Introduction",s("introduction"));s("body");field("Conclusion",s("conclusion"))})
  if not meta.is_blind{field("Acknowledgements",s("acknowledgements")+s("funding"))}
  if has(s("body")) or has(s("introduction")) or has(s("ethics-statement")) or has(s("ai-declaration")) or has(s("conflict-of-interest")){
    heading(level:1,numbering:none,"Author Declarations")
    for (name,k) in (("Ethics approval","ethics-statement"),("Use of generative artificial intelligence","ai-declaration"),("Conflict of interest","conflict-of-interest")){
      heading(level:2,numbering:none,name)
      if has(s(k)){s(k)}else{[Statement not provided.]}
    }
  }
  field("References",s("bibliography"))
  capture({appendix();s("tables");s("figures")})
  }
  context{
    let items=query(<end-parts>).map(m=>m.value)
    if mode!="legends"{
    for (i,a) in items.filter(x=>x.kind==table).enumerate(){
      if mode=="manuscript" or i>0{pagebreak(weak:true)}
      let cap=if a.label==none{none}else{[#TB #a.label. #if a.title!=none{a.title}]}
      show figure.where(kind:table):set block(breakable:true)
      figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
      if a.translated!=none{a.translated}
      if a.note!=none{a.note}
    }
    }
    let images=items.filter(x=>x.kind==image)
    if mode=="manuscript"{
    for a in images{
      pagebreak(weak:true)
      if a.label!=none{strong([#F #a.label])}
      align(center,a.body)
    }
    }
    if mode!="tables" and (images.len()>0 or has(s("figure-legends")) or mode=="legends"){
      if mode=="manuscript"{pagebreak(weak:true)}
      heading(level:1,numbering:none,if mode=="legends"{"Figure and table legends"}else{"Figure legends"})
      let legends=if mode=="legends"{items}else{images}
      for a in legends{
        if a.label!=none or a.title!=none{block(width:100%,above:6pt,below:6pt,[#if a.kind==image{F}else{TB} #a.label. #if a.title!=none{a.title}])}
        if a.translated!=none{a.translated}
        if a.note!=none{a.note}
      }
      s("figure-legends")
    }
  }
}
