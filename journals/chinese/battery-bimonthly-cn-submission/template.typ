#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let ok(x)=x not in (none,"",[],[ ])
  let v(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let aa=if meta.is_blind{()}else{meta.authors}
  let all-units=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let affiliations=all-units.map(x=>x.name).filter(ok).dedup()
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:24mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let field(c,size:10.5pt,font:zh-serif,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=aa.map(a=>{
    let e=a.at("name_en",default:"")
    if en and ok(e){e}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in affiliations).dedup().map(u=>str(affiliations.position(x=>x==u)+1))
    if affiliations.len()>1 and ids.len()>0{super(ids.join(","))}
    if a.at("corresponding",default:false){super(text("*"))}
  }).join(if en{", "}else{"，"})
  let units(en:false)={
    let rows=()
    for(i,u) in affiliations.enumerate(){
      let e=all-units.find(x=>x.name==u and ok(x.at("name_en",default:"")))
      let value=if en{if e!=none{e.name_en}}else{u}
      if ok(value){rows.push(if affiliations.len()>1{[#(i+1). #value]}else{value})}
    }
    rows.join(if en{"; "}else{"；"})
  }
  field(meta.title,font:zh-strong,size:20pt,w:"bold",pos:center,after:10pt,keep:true)
  if aa.len()>0{
    field(names(),font:zh-kai,size:13pt,pos:center,keep:true)
    if ok(units()){field([（#units()）],size:10pt,pos:center,after:9pt)}
  }
  if ok(s("abstract")){field([#strong[摘　要：]#s("abstract")],keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{field([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for(k,l) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if ok(v(k)){codes.push([#strong(l)#v(k)])}
  }
  if codes.len()>0{field(codes.join(h(2em)),size:9.5pt)}
  if ok(v("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if ok(v("title_en")){field(v("title_en"),font:latin-serif,size:14pt,w:"bold",pos:center,keep:true)}
    if aa.len()>0{
      field(names(en:true),font:latin-serif,size:11pt,pos:center,keep:true)
      if ok(units(en:true)){field([( #units(en:true) )],font:latin-serif,size:10pt,pos:center)}
    }
    if ok(s("abstract-en")){field([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{field([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:10pt)}
  }
  if not meta.is_blind{
    let notes=(("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>ok(v(x.first())))
    if notes.len()>0{
      let n=block(width:100%,{
        line(length:30%,stroke:.5pt)
        for(k,l) in notes{field([#strong(l)#v(k)],size:9pt,after:3pt)}
      })
      context{if measure(n,width:160mm).height < 50mm{place(bottom,float:true,clearance:8pt,n)}else{n}}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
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
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if ok(s("body")){s("body")}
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
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if ok(s("bibliography")){
    field([参考文献：],font:zh-strong,size:12pt,keep:true)
    {set par(justify:false);render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  }
}
