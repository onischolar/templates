#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let aa=if meta.is_blind{()}else{meta.authors}
  let all=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let en-unit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let author-name(a,english:false)={
    let n=if english{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super(text("*"))}]
  }
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",pos:center,above:4pt,below:4pt,sticky:false,indent:0em)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:calc.max(3pt,15.6pt-size),spacing:5.1pt,justify:pos==left)
    align(pos,c)
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(size:7.5pt)
  let fs=(
    if has(g("funding")){[基金项目：#g("funding")]},
    if has(g("author_bio")){[第一作者简介：#g("author_bio")]},
    if has(g("corresponding_bio")){[通讯作者简介：#g("corresponding_bio")]},
    if has(g("corresponding_phone")){[电话：#g("corresponding_phone")]},
    aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[通讯作者：#a.name；E-mail: #a.email]).join("；")
  ).filter(has)
  let star(_)=text("*")
  row([#meta.title#if not meta.is_blind and fs.len()>0{footnote(numbering:star,fs.join(linebreak()))}],
    size:22pt,font:zh-strong,weight:"regular",above:12pt,below:9pt,sticky:true)
  if not meta.is_blind and fs.len()>0{counter(footnote).update(0)}
  if aa.len()>0{row(aa.map(a=>author-name(a)).join("，"),font:zh-fangsong,size:14pt,sticky:true)}
  if units.len()>0{
    let addr=units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u.name]).join("；")
    row([（#addr）],size:7.5pt,sticky:true)
  }
  if has(s("abstract")){row([#text(font:zh-strong,"[摘 要]")#h(.5em)#s("abstract")],size:9pt,pos:left,indent:2em)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,"[关键词]")#h(.5em)#meta.keywords_list.join("；")],size:9pt,pos:left,indent:2em)}
  let classification=(
    if has(g("clc")){[#text(font:zh-strong,"[中图分类号]") #g("clc")]},
    if has(g("document_code")){[#text(font:zh-strong,"[文献标志码]") #g("document_code")]},
    if has(g("article_number")){[#text(font:zh-strong,"[文章编号]") #g("article_number")]}
  ).filter(has)
  if classification.len()>0{row(classification.join(h(1em)),size:9pt,pos:left,indent:2em)}
  if has(g("title_en")){row(g("title_en"),size:16pt,font:latin-serif,weight:"bold",above:10pt,sticky:true)}
  let en-names=aa.filter(a=>has(a.at("name_en",default:""))).map(a=>author-name(a,english:true))
  if en-names.len()>0{row(en-names.join(", "),size:14pt,font:latin-serif,sticky:true)}
  let en-addresses=units.enumerate().filter(((i,u))=>en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u).name_en])
  if en-addresses.len()>0{row([(#en-addresses.join("; "))],size:7.5pt,font:latin-serif,style:"italic",sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pos:left,below:10pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt)
  show heading:set block(above:8pt,below:5.1pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  set figure(gap:5.1pt,placement:none)
  show figure:set block(above:8pt,below:8pt)
  show figure:set text(font:zh-serif,size:9pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and has(s("acknowledgements")){row([#text(font:zh-strong)[致谢：]#s("acknowledgements")],font:zh-kai,pos:left)}
  if has(s("bibliography")){
    row([参考文献：],size:9pt,font:zh-strong,pos:left,above:10pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt)
  }
}
