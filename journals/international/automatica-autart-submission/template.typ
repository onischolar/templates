#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(memberships).flatten().dedup()
  let corr=if get("corresponding_author")!=""{authors.find(a=>a.name==get("corresponding_author"))}
    else{authors.find(a=>a.at("email",default:"")!="")}
  let named=authors.map(a=>{
    let n=memberships(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    [#a.name#if n!="" or a==corr{super(n+(if a==corr{"*"}else{""}))}]
  }).join([, ])
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:43.65pt,right:49.5pt,top:72.15pt,bottom:95pt),header:none,footer-descent:5pt,numbering:none,
    footer:context{
      let p=counter(page).get().first()
      if p>1{align(center,text(size:10pt,str(p)))}
    })
  set columns(gutter:24pt)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1pt,spacing:9pt,first-line-indent:0pt,justify:true)
  let centered(body,size,lead,before,bold:false,italic:false)=block(width:100%,above:before,below:0pt,{
    set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    align(center,text(body,size:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"}))
  })
  let keys=meta.at("keywords_list",default:())
  let front=block(width:100%,{
    v(14pt)
    centered(meta.title,17.25pt,3.4pt,0pt,bold:true)
    if authors.len()>0{
      centered(named,14.35pt,3.65pt,36pt)
      for (i,u) in units.enumerate(){
        centered([#super(numbering("a",i+1))#u],9pt,3pt,if i==0{12pt}else{6pt},italic:true)
      }
      if corr!=none and corr.at("email",default:"")!=""{
        centered([*Corresponding author:* #corr.name; #link("mailto:"+corr.email,corr.email)],9pt,3pt,7pt)
      }
      if get("present_addresses")!=""{
        centered([*Present address:* #get("present_addresses")],9pt,3pt,5pt)
      }
    }
    if "abstract" in slots or keys.len()>0{
      v(23pt)
      line(length:100%,stroke:.4pt)
      v(6pt)
      set text(size:9pt)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
      if "abstract" in slots{
        block(above:0pt,below:6pt,sticky:true,text(weight:"bold")[Abstract])
        block(above:0pt,below:0pt,width:100%,slots.abstract)
      }
      if keys.len()>0{
        block(above:10pt,below:0pt,width:100%,[_Key words:_ #keys.join("; ")])
      }
      v(7pt)
      line(length:100%,stroke:.4pt)
    }
  })
  place(top,scope:"parent",float:true,clearance:18pt,front)
  set heading(numbering:"1.1")
  show heading:set block(above:10pt,below:13pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(style:"italic",weight:"regular",size:9pt)
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.4pt,bottom:.4pt)}else{none},inset:2.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:9pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  for (title,k) in (([Funding],if meta.is_blind{"anonymous_funding"}else{"funding"}),
    ([Declaration of competing interest],if meta.is_blind{"anonymous_disclosures"}else{"disclosures"}),
    ([Data availability],if meta.is_blind{"anonymous_data_availability"}else{"data_availability"})) {
    if get(k)!=""{heading(numbering:none,title);get(k);parbreak()}
  }
  if "appendix" in slots{
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    let n(n)=numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))+"."+str(n)
    set figure(numbering:n)
    set math.equation(numbering:k=>[(#n(k))])
    show heading.where(level:1):it=>{
      let tag=context counter(heading).display("A")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[#tag #h(.65em) #it.body])
    }
    slots.appendix
  }
  let ai=slots.at("ai-declaration",default:none)
  if ai not in (none,[],[ ]){heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process];ai;parbreak()}
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgements];slots.acknowledgements}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:3pt,hanging-indent:9pt)
  }
}
