#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[])
  let mode = meta.at("output",default:"preview")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let gray=luma(217)
  let title-unit(u)=if present(u.at("name_en",default:"")){u.name_en}else{u.name}
  let values(k)=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).filter(p=>p.len()==2)
  let byname(k,name,default:"")={
    let item=values(k).find(p=>p.first()==name)
    if item!=none{item.last()}else{default}
  }
  let txt(c,size:11pt,font:("Calibri",)+latin-sans,lead:3.5pt,a:left)={
    set text(font:font,size:size,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(a,c)
  }
  let line(c,size:11pt,font:("Calibri",)+latin-sans,lead:3.5pt,a:left,above:3.5pt,below:3.5pt,keep:false)=block(width:100%,above:above,below:below,sticky:keep,
    txt(c,size:size,font:font,lead:lead,a:a))
  if mode=="title-page" and meta.is_blind {block(width:100%,align(center,strong(meta.title)));return}
  if named{
    page(paper:"a4",margin:(x:25mm,top:27.45pt,bottom:46pt),{
      let brand=grid(columns:(1fr,1fr),rows:69pt,align:center+horizon,
        block(width:100%,height:69pt,stroke:.45pt+black,
          align(center+horizon,image("title-brand.png",width:214.8pt,alt:"MOJET"))),
        block(width:100%,height:69pt,stroke:.45pt+black,fill:luma(242),
          align(center+horizon,text(font:("Calibri",)+latin-sans,size:14pt,weight:"bold")[MOJET TITLE PAGE])))
      brand
      v(27.1pt)
      line(strong(meta.title),size:14pt,font:latin-serif,a:center,keep:true)
      v(14.7pt)
      if authors.len()>0{
        line([Authors Names: #authors.map(a=>a.name).join(", ")],size:14pt,font:latin-serif,a:center,keep:true)
        v(19.7pt)
      }
      let field(name,value)=line([#name #value],above:3.5pt,below:3.5pt)
      let person(a)={
        field([Full Name\*:],a.name)
        field([Academic Title\*:],byname("academic_titles",a.name))
        field([Affiliation (University, Faculty, Department)\*:],a.affiliation_list.map(title-unit).filter(present).dedup().join("; "))
        if present(byname("expertise",a.name)){field([Field of Expertise:],byname("expertise",a.name))}
        field([E-mail Address\*:],byname("author_emails",a.name,default:a.at("email",default:"")))
        field([ORCID ID\*:],byname("author_orcids",a.name,default:a.at("orcid",default:"")))
        if present(byname("postal_addresses",a.name)){field([Postal Address:],byname("postal_addresses",a.name))}
      }
      for (i,a) in authors.enumerate(){
        line(strong([Author #(i+1)]),above:if i==0{0pt}else{14.5pt},keep:true)
        person(a)
      }
      let contact=authors.find(a=>a.name==g("corresponding_author"))
      if contact!=none{
        line(strong([Corresponding Author:]),size:14pt,font:latin-serif,above:23pt,below:14pt,keep:true)
        person(contact)
      }
      if authors.len()>0{line([\* Required.],above:13pt)}
      line(strong([Declarations]),size:12pt,font:latin-serif,above:14pt,below:11pt,keep:true)
      for (label,k) in (
        ([Declaration of Generative AI and AI Assisted Technologies],"ai_disclosure"),
        ([Ethical Approval],"ethics"),
        ([Conflict of Interest],"conflicts"),
        ([Consent for Publication],"consent"),
        ([Availability of Data and Materials],"data_availability"),
        ([Funding],"funding"),
        ([Authors’ Contributions],"contributions"),
        ([Acknowledgements],"acknowledgements"),
      ){
        let statement=if k=="acknowledgements"{s(k)}else{g(k)}
        line(strong(label),font:latin-serif,above:6pt,below:6pt,keep:present(statement))
        if present(statement){line(statement,font:latin-serif,above:2.2pt,below:6pt)}
      }
    })
  }
  if mode!="title-page"{
    let first=<mojet-first-page>
    let hdr=block(width:100%,height:15.15pt,{
      set text(font:("Calibri",)+latin-sans,size:10pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
      place(top+left,image("manuscript-brand.jpg",width:52.8pt,alt:"MOJET"))
      place(top+left,dx:65.45pt,dy:1.1pt,[Malaysian Online Journal of Educational Technology])
    })
    let folio=context{
      let start=query(first).first().location().page()
      block(width:100%,height:19.35pt,fill:gray,{
        set text(font:("Calibri",)+latin-sans,size:10pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
        place(top+left,dx:253.85pt,dy:3.1pt,str(if mode=="preview" and named{here().page()}else{here().page() - start + 1}))
        place(top+left,dx:418.81pt,dy:3.1pt,emph([www.mojet.net]))
      })
    }
    page(paper:"a4",margin:(x:20mm,top:61.45pt,bottom:76pt),header-ascent:22.3pt,header:hdr,footer-descent:17.7pt,footer:folio,{
      [#metadata(none)#first]
      set text(font:("Calibri",)+latin-sans,size:11pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:28.35pt,all:true),leading:2.45pt,spacing:8.45pt,justify:true)
      block(width:354.7pt,inset:(x:0pt,y:17.25pt),fill:gray,below:15.75pt,sticky:true,
        txt(strong(meta.title),size:18pt,font:("Trebuchet MS",)+latin-sans,lead:6.5pt))
      if present(s("abstract")) or meta.at("keywords_list",default:()).len()>0{
        block(width:340.15pt,breakable:true,fill:gray,stroke:.45pt+black,inset:(x:5.7pt,y:6pt),below:12pt,{
          if present(s("abstract")){
            line(strong([ABSTRACT]),size:12pt,keep:true,below:12.5pt)
            {set text(size:10pt);set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt,justify:true);s("abstract")}
          }
          if meta.at("keywords_list",default:()).len()>0{
            line([#strong([Keywords:]) #meta.keywords_list.join(", ")],size:10pt,above:10.5pt)
          }
        })
      }
      set heading(numbering:none)
      let head(c,depth:1)={
        let shift=if depth>1{28.35pt}else{0pt}
        block(width:100%,inset:(left:shift),above:8.45pt,below:6pt,sticky:true,
          txt(strong(if depth==1{upper(c)}else{c}),size:if depth==1{12pt}else{11pt}))
      }
      show heading:hd=>head(hd.body,depth:hd.depth)
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:image):it=>context {
        let gap=text.size+par.leading
        if it.placement==none{block(above:gap,below:gap,it)}
        else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
      }
      show figure.where(kind:table):set block(breakable:true)
      show figure.where(kind:table):f=>block(width:100%,breakable:true,align(left,f))
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
        let title=[#strong([#c.supplement #c.counter.display(c.numbering).]) #emph(c.body)]
        if c.kind==table{block(width:100%,inset:(left:28.35pt),align(left,txt(title)))}
        else{txt(title,a:center)}
      })
      set table(stroke:(x,y)=>if y==0{(top:.75pt,bottom:.45pt)}else{none},align:left+top,inset:4pt)
      show table.cell:set par(first-line-indent:0pt,leading:2.45pt,spacing:2.45pt,justify:false)
      if present(s("body")){s("body")}
      if present(s("body")) {
        head([Declarations],depth:2)
        line([See the separate Title Page.],above:2.45pt,below:6pt)
      }
      if present(s("bibliography")){
        head([References])
        render-bib(s("bibliography"),size:11pt,leading:2.45pt,hanging-indent:28.35pt,entry-spacing:2.45pt)
      }
      if present(s("appendix")){head([Appendix]);s("appendix")}
    })
  }
}
