#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let persons=if meta.is_blind{()}else{meta.authors}
  let affiliations=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=affiliations.map(u=>u.name).filter(filled).dedup()
  let pgeo=(paper:"a4",margin:(x:20mm,top:20mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  let whole-width=170mm
  set page(..pgeo,columns:2)
  set columns(gutter:5.5mm)
  set document(title:meta.title,author:persons.map(a=>a.name))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",alignment:left,gap:5pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:alignment==left)
    align(alignment,c)
  })
  let author-line(en:false)=persons.map(a=>{
    let tr=a.at("name_en",default:"")
    if en and filled(tr){tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len()>1 and ids.len()>0{super(ids.map(n=>str(names.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"　"})
  let units(en:false)={
    let list=()
    for (i,n) in names.enumerate(){
      let u=affiliations.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let val=if en{if u!=none{u.name_en}}else{n}
      if filled(val){list.push(if names.len()>1{[#(i+1). #val]}else{val})}
    }
    list.join(if en{"; "}else{"；"})
  }
  let front()={
    row(meta.title,size:20pt,font:zh-strong,alignment:center,gap:12pt,keep:true)
    if persons.len()>0{
      row(author-line(),size:14pt,font:zh-kai,alignment:center,keep:true)
      if filled(units()){row([（#units()）],size:9pt,alignment:center,gap:10pt,keep:true)}
    }
    if filled(part("abstract")){row([#text(font:zh-strong)[摘要：]#part("abstract")],font:zh-kai,keep:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai)}
    let codes=()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标志码：")){if filled(field(k)){codes.push([#text(font:zh-strong)[#l]#field(k)])}}
    if codes.len()>0{row(codes.join(h(2em)),size:9pt,gap:9pt)}
    if filled(field("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if filled(field("title_en")){row(field("title_en"),size:16pt,font:latin-serif,weight:"bold",alignment:center,gap:9pt,keep:true)}
      if persons.len()>0{
        row(author-line(en:true),size:11pt,font:latin-serif,alignment:center,keep:true)
        if filled(units(en:true)){row(emph([( #units(en:true) )]),size:9pt,font:latin-serif,alignment:center,gap:8pt)}
      }
      if filled(part("abstract-en")){row([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,gap:9pt)}
    }
  }
  let info=if meta.is_blind{()}else{
    (("received_date","收稿日期："),("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者简介："),("contact_address","联系信息：")).filter(x=>filled(field(x.first())))
  }
  let first-notes()=block(width:100%,{
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:35%,stroke:.5pt)
    for (k,l) in info{[#text(font:zh-strong)[#l]#field(k)];parbreak()}
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:11pt)
  show heading:set block(above:6pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}

  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)

  let body=part("body")
  let main()={
    if filled(body){body}
    if filled(part("appendix")){{
      let ap-content=part("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
    if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    if filled(part("bibliography")){
      row([参考文献：],font:zh-strong,size:10pt,keep:true)
      {set par(justify:false);render-bib(part("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
    }
  }
  context{
    let fheight=measure(block(width:whole-width,front()),width:whole-width).height
    let nh=if info.len()>0{measure(first-notes(),width:(whole-width - 5.5mm)/2).height}else{0pt}
    if filled(body) and fheight+nh+65pt < 255mm{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if info.len()>0{place(bottom,float:true,clearance:7pt,first-notes())}
      main()
    }else{
      set page(..pgeo,columns:1)
      if info.len()>0 and nh < 55mm{place(bottom,float:true,clearance:7pt,first-notes())}
      front()
      if info.len()>0 and nh >= 55mm{first-notes()}
      if filled(body){set page(..pgeo,columns:2);main()}else{main()}
    }
  }
}
