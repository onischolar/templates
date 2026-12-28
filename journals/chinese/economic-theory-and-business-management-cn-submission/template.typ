#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let enunit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names-en=authors.filter(a=>has(a.at("name_en",default:""))).map(a=>[
    #a.name_en#if units.len()>1 and ids(a).len()>0{super(ids(a).join(","))}
  ]).join([, ])
  let addr-en=units.enumerate().filter(((i,u))=>enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#enunit(u).name_en
  ]).join([; ])
  let unit-names(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let groups=authors.map(a=>if unit-names(a).len()==0{("",)}else{unit-names(a)}).flatten().dedup()
  let first-author=authors.first(default:none)
  let first-unit=if first-author!=none{unit-names(first-author).first(default:"")}else{""}
  let people=groups.map(k=>{
    let aa=authors.filter(a=>if has(k){k in unit-names(a)}else{unit-names(a).len()==0})
    let ns=aa.map(a=>[#a.name#if a.at("corresponding",default:false){[（通讯作者）]}]).join("、")
    let contact=if k==first-unit{first-author}else{none}
    let details=(
      if has(k){[，#k]},
      if contact!=none and has(g("postal_code")){[，邮政编码：#g("postal_code")]},
      if contact!=none and has(contact.at("email",default:"")){[，电子信箱：#contact.email]}
    ).filter(has).join()
    [#ns#details]
  }).join([；])
  let body-pitch=15.6pt
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,body-pitch - size),spacing:5.1pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:27mm,right:27mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let star(_)=text("*")
  let fc=counter(footnote)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.5em)#e.note.body])
  }
  set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
  let intro=if named{(
    if has(people){[#people。]},
    if has(g("author_bio")){[ #g("author_bio")]},
    if has(g("funding")){[ #g("funding")]},
    if has(s("acknowledgements")){[ #s("acknowledgements")]},
    if authors.len()>0 or has(g("funding")) or has(s("acknowledgements")){[ 文责自负。]}
  ).filter(has).join()}else{[]}
  row([#meta.title#if has(intro){footnote(numbering:star,intro)}],
    font:zh-strong,size:26pt,weight:"regular",pos:center,below:8pt,sticky:true)

  if has(g("subtitle")){row(g("subtitle"),size:12pt,pos:center,below:6pt,sticky:true)}
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:12pt,font:zh-fangsong,pos:center,below:8pt,sticky:true)}
  if has(s("abstract")){row([#text(font:zh-strong)[提　　要]#h(1em)#s("abstract")],font:zh-fangsong,below:2pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("；")],font:zh-fangsong,below:5pt)}
  let hnum(..v)={
    let a=v.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}else if a.len()==4{numbering("(1)",n)}else{circ(n)}
  }
  set heading(numbering:hnum)
  show heading:set text(size:10.5pt,font:zh-strong,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:4):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  set figure(gap:4pt)
  show figure:set block(above:5.1pt,below:5.1pt)
  show figure:set text(font:zh-fangsong,size:10.5pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>text(font:zh-strong,size:9pt,weight:"regular",c)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  if has(s("body")){s("body")}
  if has(s("appendix")){{
      let ap-content=s("appendix")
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
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    row([参考文献],font:zh-strong,size:9pt,above:12pt,below:4pt,sticky:true)
    set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and has(l.last()))
    let numeric=entries.any(e=>e.label!=none)
    let ordered=if numeric{entries}else{entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.at("order",default:e.index)))}
    let exact=ordered.map(e=>{
      let o=overrides.find(x=>x.first()==e.key)
      if o!=none{e.insert("body",text(o.last()))}
      if not numeric{e.insert("label",none)}
      e
    })
    if has(manual){render-bib(manual,size:9pt,leading:4.5pt)}
    if exact.len()>0{oni-bib-default(mode:"hanging",entries:exact,leading:4.5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(g("title_en")){row(g("title_en"),font:latin-serif,size:16pt,pos:center,above:14pt,below:7pt,sticky:true)}
    if has(g("subtitle_en")){row(g("subtitle_en"),font:latin-serif,size:12pt,pos:center,below:7pt,sticky:true)}
    if has(names-en){row(names-en,font:latin-serif,size:14pt,pos:center,below:6pt,sticky:true)}
    if has(addr-en){row([(#addr-en)],font:latin-serif,size:10.5pt,pos:center,below:6pt,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,below:4pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(s("other")){s("other")}
}
