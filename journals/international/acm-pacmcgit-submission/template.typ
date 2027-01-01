#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("ethics-considerations","ethics-considerations-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=("Linux Libertine O",)+latin-serif
  let sans=("Linux Biolinum O",)+latin-sans
  let field(k)=meta.at(k,default:"")
  let take(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"")
  let names=authors.map(a=>a.name)
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
  let running-title=if field("running_title")!=""{field("running_title")}else{meta.title}
  let short-title(s)={
    let words=s.split(" ")
    if s.clusters().len()<=72{s}
    else{
      let acc=""
      for word in words{
        if (acc+" "+word).clusters().len()>69{break}
        acc=if acc==""{word}else{acc+" "+word}
      }
      if acc==""{""}else{acc+"…"}
    }
  }
  let article=if blind{""}else{field("publication_id")}
  let folio=context{
    let p=counter(page).get().first()
    if p>1{
      set text(size:8pt,font:serif)
      let v=if article!=""{article+":"+str(p)}else{str(p)}
      let people=if blind{[Anon.]}else if names.len()==0{[]}else if names.len()==1{names.first().split(" ").last()}else{[#names.first().split(" ").last() et al.]}
      grid(columns:if calc.even(p){(auto,1fr)}else{(1fr,auto)},align:(left,right),column-gutter:8pt,
        if calc.even(p){v}else{short-title(running-title)},
        if calc.even(p){people}else{v})
    }
  }
  set document(title:meta.title,author:names)
  set page(width:486pt,height:720pt,margin:(left:45.8pt,right:45.8pt,top:84pt,bottom:50pt),header:folio,header-ascent:14.65pt,
    footer:if not blind and field("publication_footer")!=""{context align(if calc.even(counter(page).get().first()){left}else{right},text(size:8pt,field("publication_footer")))}else{none},numbering:none)
  set text(font:serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:10pt)
  set par.line(numbering:if field("line_numbers")==true{n=>text(size:7pt,fill:red,str(n))}else{none},number-align:left,number-clearance:19pt)
  set heading(numbering:"1.1",supplement:[Section])
  show heading:set text(font:sans,size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set block(above:9pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):x=>context{
    let num=if x.numbering==none{[]}else{[#numbering(x.numbering,..counter(heading).at(x.location())) ]}
    text(font:sans,size:10pt,style:"italic",weight:"regular")[#num#x.body. ]
  }
  show heading.where(level:4):x=>[ #emph[#x.body.] ]
  show raw:set text(font:mono-stack,size:9pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  set enum(numbering:"(1)")
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt)
  {
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:9pt,text(font:sans,size:14.4pt,weight:"bold",meta.title))
    if blind{block(below:6pt,text(font:sans,size:11pt,[ANONYMOUS AUTHOR(S)]))}
    else{
      for unit in authors.map(units).dedup(){
        let group=authors.filter(a=>units(a)==unit)
        block(spacing:2pt,[
          #text(font:sans,size:11pt,upper(group.map(a=>a.name).join(", ",last:" and ")))#if unit!=""{[, #text(size:9pt,unit)]}
        ])
      }
      if names.len()>0{v(6pt)}
    }
    let teaser=take(if blind{"teaser-blind"}else{"teaser"})
    if has(teaser){teaser}
    set text(size:9pt)
    set par(justify:true,first-line-indent:0pt)
    if has(take("abstract")){block(below:5pt,slots.abstract)}
    if field("ccs_concepts")!=""{block(above:3pt,below:3pt,[CCS Concepts: #field("ccs_concepts").split(";").map(x=>[• #x]).join([; ])])}
    if meta.keywords_list.len()>0{block(above:3pt,below:3pt,[Additional Key Words and Phrases: #meta.keywords_list.join(", ")])}
    if not blind and field("reference_format")!=""{block(above:4pt,below:4pt,[#strong[ACM Reference Format:] #linebreak() #field("reference_format")])}
  }
  if names.len()>0{
    place(bottom+left,float:true,clearance:6pt,block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1pt,spacing:1pt,justify:false)
      line(length:48pt,stroke:.4pt)
      [Authors’ Contact Information: #authors.map(a=>{
        let values=([#a.name],)
        let unit=units(a)
        let mail=a.at("email",default:"")
        if unit!=""{values.push([#unit])}
        if mail!=""{values.push(link("mailto:"+mail,mail))}
        values.join([, ])
      }).join([; ]).]
    }))
  }
  oni-run-in-headings(slots.body,levels:(3,4))
  let data=take(if blind{"data-availability-blind"}else{"data-availability"})
  if has(data){heading(numbering:none)[Data Availability];data}
  if has(take("ethics-considerations")){heading(numbering:none)[Ethical Considerations];slots.at("ethics-considerations")}
  if has(take("ai-use")){heading(numbering:none)[AI Use];slots.at("ai-use")}
  if not blind and has(take("acknowledgements")){heading(numbering:none)[Acknowledgments];slots.acknowledgements}
  if has(take("bibliography")){heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:10pt)}
  else if has(take("bib_manual")){heading(numbering:none)[References];slots.bib_manual}
  if has(take("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    oni-run-in-headings(slots.appendix,levels:(3,4))
  }
}
