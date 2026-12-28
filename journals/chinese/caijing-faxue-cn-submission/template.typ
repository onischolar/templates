#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(p=>p.at("affiliation_list",default:())).flatten()
  let units=all.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"〔1〕")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let band(c,face:zh-serif,sz:11pt,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:face,size:sz,weight:w)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=people.map(p=>{
    let e=p.at("name_en",default:"")
    if en and has(e){e}else{p.name}
  }).join(if en{", "}else{"　"})
  let organizations(en:false)={
    let out=()
    for n in units{
      let a=all.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let s=if en{if a!=none{a.name_en}}else{n}
      if has(s){out.push(s)}
    }
    out.join(if en{"; "}else{"；"})
  }
  let info=if meta.is_blind{()}else{
    (("author_bio","作者简介："),("funding","基金项目：")).filter(x=>has(field(x.first())))
  }
  let author-box=block(width:100%,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    line(length:30%,stroke:.5pt)
    if has(organizations()){[ #strong[作者单位：]#organizations() ];parbreak()}
    for (k,l) in info{[#strong[#l]#field(k)];parbreak()}
  })
  if info.len()>0 or has(organizations()){
    context{if measure(author-box,width:156mm).height < 50mm{place(bottom,float:true,clearance:7pt,author-box)}}
  }
  if has(meta.title){band(meta.title,sz:21pt,pos:center,after:10pt,keep:has(field("subtitle")) or people.len()>0)}
  if has(field("subtitle")){band([——#field("subtitle")],sz:14pt,pos:center,keep:people.len()>0)}
  if people.len()>0{band(names(),face:zh-kai,sz:13pt,pos:right,after:12pt)}
  if has(part("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(y:6pt),stroke:(top:.7pt,bottom:.7pt),{
      if has(part("abstract")){band([#text(font:zh-strong,weight:"bold")[内容提要：]#part("abstract")],face:zh-kai,sz:11pt)}
      if meta.keywords_list.len()>0{band([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("　")],face:zh-kai,after:0pt)}
    })
  }
  if info.len()>0 or has(organizations()){
    context{if measure(author-box,width:156mm).height >= 50mm{author-box}}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{[（#n.last()）]}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show heading:set align(left)
  show heading.where(level:1):set align(center)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(part("appendix")){render-appendix(part("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bib_manual")){heading(numbering:none)[补充文献];part("bib_manual")}
  if has(field("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(field("title_en")){band(field("title_en"),face:latin-serif,sz:15pt,w:"bold",pos:center,keep:has(field("subtitle_en")) or people.len()>0)}
    if has(field("subtitle_en")){band(field("subtitle_en"),face:latin-serif,sz:12pt,pos:center)}
    if people.len()>0{
      band(names(en:true),face:latin-serif,pos:center,keep:has(organizations(en:true)))
      if has(organizations(en:true)){band(organizations(en:true),face:latin-serif,sz:10pt,pos:center)}
    }
    if has(part("abstract-en")) or meta.keywords_en_list.len()>0{
      block(width:100%,inset:(y:6pt),stroke:(top:.7pt,bottom:.7pt),{
        if has(part("abstract-en")){band([#strong[Abstract: ]#part("abstract-en")],face:latin-serif)}
        if meta.keywords_en_list.len()>0{band([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,after:0pt)}
      })
    }
  }
  if not meta.is_blind{
    if has(field("contact_address")){band([#strong[联系方式：]#field("contact_address")],sz:10pt)}
    if has(field("corresponding_info")){band([#strong[通信作者：]#field("corresponding_info")],sz:10pt)}
  }
}
