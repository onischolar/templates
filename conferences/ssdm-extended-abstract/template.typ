#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let e(a)=a.at("email",default:"")
  let emails=people.map(e).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:17mm,right:16mm),columns:2,numbering:none)
  set columns(gutter:5mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:.8em,bottom-edge:-.2em)
  set par(justify:true,first-line-indent:(amount:3mm,all:true),leading:2pt,spacing:2pt)
  show: oni-figures
  set figure(gap:5pt)
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  set table(inset:3pt,align:left+top)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.],number-align:right)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:2pt)
  set heading(numbering:"1.")
  show heading.where(level:1):set text(size:10pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:2):set text(size:10pt,weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:3):set heading(numbering:none)
  let centerline(value,size:10pt,weight:"regular",gap:2pt)=if has(value){
    block(width:100%,below:gap,sticky:true,{
      set text(size:size,weight:weight)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
      align(center,value)
    })
  }
  let front=block(width:100%,{
    centerline(meta.title,size:14pt,weight:"bold",gap:10pt)
    if people.len()>0{
      centerline(people.map(a=>[#a.name#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]),size:12pt,gap:4pt)
      for (i,u) in orgs.enumerate(){centerline([#if orgs.len()>1{super(str(i+1))}#u])}
      for a in people.filter(a=>a.at("corresponding",default:false) or e(a)!=""){
        let contact=([#if has(a.at("phone",default:"")){[#text("*Phone:") #a.phone]}],[#if has(e(a)){[#text("*E-mail:") #e(a)]}]).filter(has)
        if contact.len()>0{centerline(contact.join([   ]))}
      }
    }
  })
  place(top,scope:"parent",float:true,clearance:10pt,front)
  if has(s("abstract")){
    block(width:100%,above:4pt,below:8pt,{
      set text(size:10pt,weight:"bold")
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      [Abstract]
      parbreak()
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,below:5pt,[Keywords: #meta.keywords_list.join(", ")])}
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none)[Acknowledgements]
    s("acknowledgements")
  }
  if has(s("appendix")){
    let contents=s("appendix")
    let pieces=contents.fields().at("children",default:(contents,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    counter(heading).update(0)
    for i in range(count){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.slice(1))}
        },supplement:[Appendix])
        set figure(numbering:n=>[#letter#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
        show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        if cuts.len()==0{heading(numbering:none)[Appendix A]}
        let from=if i==0{0}else{cuts.at(i)}
        let to=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        pieces.slice(from,to).join()
      }
    }
  }
  let bibmanual=s("bib_manual")
  let bibliography=s("bibliography")
  if has(bibmanual) or has(bibliography){
    heading(numbering:none)[References]
    if has(bibliography){render-bib(bibliography,size:9pt,leading:2pt,entry-spacing:2pt)}
    else if has(bibmanual){render-bib(bibmanual,size:9pt,leading:2pt,entry-spacing:2pt)}
  }
}
