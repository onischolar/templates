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
  set page(paper:"a4",margin:(top:19.05mm,bottom:25.4mm,x:16mm),columns:2,numbering:none,header:align(right,text(size:10pt,m("conference_name"))),footer:align(left,text(size:10pt,m("copyright_line"))))
  set columns(gutter:6.35mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:.8em,bottom-edge:-.2em)
  set par(justify:true,first-line-indent:(amount:5.1mm,all:true),leading:2pt,spacing:2pt)
  show: oni-figures
  set figure(gap:5pt)
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption: it=>layout(size=>{
    if measure(it).width<=size.width{align(center,it)}
    else{set par(justify:true);align(left,it)}
  })
  set table(inset:3pt,align:left+top)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.],number-align:right)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:2pt)
  let num(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:num)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show heading:set block(above:9pt,below:4pt,sticky:true,width:100%)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>smallcaps(h)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  let centerline(value,size:10pt,weight:"regular",gap:2pt)=if has(value){
    block(width:100%,below:gap,sticky:true,{
      set text(size:size,weight:weight)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
      align(center,value)
    })
  }
  let front=block(width:100%,{
    centerline(meta.title,size:24pt,gap:17pt)
    if people.len()>0{
      centerline(people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]),size:10pt,gap:3pt)
      for (i,u) in orgs.enumerate(){centerline([#(i+1) #u],size:10pt)}
      for a in people.filter(a=>e(a)!=""){centerline([#if a.at("corresponding",default:false){"*"}#e(a)],size:10pt)}
    }
  })
  place(top,scope:"parent",float:true,clearance:9pt,front)
  if has(s("abstract")){
    block(width:100%,above:4pt,below:4pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
      [#emph[Abstract]—#s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(size:9pt,weight:"bold",[#emph[Keywords]—#meta.keywords_list.sorted(key: lower).join(", ")]))
  }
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
    if has(bibliography){render-bib(bibliography,size:8pt,leading:2pt,entry-spacing:2pt)}
    else if has(bibmanual){render-bib(bibmanual,size:8pt,leading:2pt,entry-spacing:2pt)}
  }
}
