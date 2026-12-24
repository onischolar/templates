#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:24pt-size,spacing:12pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let cats=(research:"论著",review:"综述",case:"病例报告",method:"技术方法",short:"短篇论著",other:"")
  if ok(cats.at(g("article_type"),default:"")){row(cats.at(g("article_type")),font:zh-strong,pos:right,sticky:true)}
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",below:8pt,sticky:true)
  row(names(),sticky:true)
  row(addresses(),below:8pt)
  if ok(s("abstract")){row([#strong[\[摘　要\]] #s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[\[关键词\]] #meta.keywords_list.join("；")])}
  if ok(g("clc")){row([#strong[\[中图分类号\]] #g("clc")])}
  row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",above:10pt,sticky:true)
  row(names(en:true),font:latin-serif,sticky:true)
  row(addresses(en:true),font:latin-serif,below:8pt)
  if ok(s("abstract-en")){row([#strong[ABSTRACT] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if not meta.is_blind{
    if ok(g("funding")){row([#strong[基金项目：]#g("funding")])}
    if ok(g("funding_en")){row([Supported by #g("funding_en")],font:latin-serif)}
    let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    let contact=if ok(g("corresponding")){g("corresponding")}else{emails}
    if ok(contact){row([#strong[通信作者：]#contact])}
  }
  v(12pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:6pt,placement:none)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and ok(s("acknowledgements")){row([（志谢：#s("acknowledgements")）],above:12pt)}
  if ok(g("conflicts")){row([#strong[利益冲突]　#g("conflicts")],above:6pt)}
  if not meta.is_blind and ok(g("contribution")){row([#strong[作者贡献声明]　#g("contribution")],above:6pt)}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献],font:zh-strong,weight:"bold",above:12pt,sticky:true)
    render-bib(s("bibliography"),size:12pt,leading:12pt,hanging-indent:2em)
  }
}
